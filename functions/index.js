let functions;
let admin;

try {
  functions = require('firebase-functions');
  admin = require('firebase-admin');
  if (!admin.apps.length) {
    admin.initializeApp();
  }
} catch (_) {
  // Dependencies will be installed in Firebase environment or npm install
}

/**
 * Pure business logic for processing approved incident alerts.
 * Exported for testability without requiring live Firebase servers.
 */
async function processIncidentAlert({
  reportId,
  beforeData,
  afterData,
  db = admin && admin.apps && admin.apps.length ? admin.firestore() : null,
  messaging = admin && admin.apps && admin.apps.length ? admin.messaging() : null,
}) {
  // If report was deleted or does not exist, nothing to do.
  if (!afterData) {
    return { status: 'skipped', reason: 'document_deleted' };
  }

  const wasApproved = beforeData && beforeData.status === 'approved';
  const isNowApproved = afterData.status === 'approved';

  // Only trigger when the report becomes approved
  if (!isNowApproved || wasApproved) {
    return { status: 'skipped', reason: 'not_newly_approved' };
  }

  const lineId = afterData.lineId;
  if (!lineId) {
    return { status: 'skipped', reason: 'no_line_id' };
  }

  // 1. Fetch line details for a readable notification title
  let lineCode = '';
  let lineName = lineId;
  try {
    const lineDoc = await db.collection('lines').doc(lineId).get();
    if (lineDoc.exists) {
      const data = lineDoc.data();
      lineCode = data.code || '';
      lineName = data.name || lineId;
    }
  } catch (err) {
    console.warn(`Could not load line details for ${lineId}:`, err);
  }

  // 2. Query all users who have favorited this line
  const favoritesSnapshot = await db
    .collectionGroup('favorites')
    .where('targetId', '==', lineId)
    .where('type', '==', 'line')
    .get();

  if (favoritesSnapshot.empty) {
    console.log(`No users found with line ${lineId} favorited.`);
    return { status: 'completed', notifiedCount: 0 };
  }

  const userIds = new Set();
  favoritesSnapshot.forEach((doc) => {
    // Document path format: users/{userId}/favorites/{favId}
    const pathParts = doc.ref.path.split('/');
    if (pathParts.length >= 2 && pathParts[0] === 'users') {
      userIds.add(pathParts[1]);
    }
  });

  // 3. Collect active FCM tokens for these users
  const tokens = [];
  const tokenToUid = new Map();

  const userDocs = await Promise.all(
    Array.from(userIds).map((uid) => db.collection('users').doc(uid).get())
  );

  for (const userDoc of userDocs) {
    if (userDoc.exists) {
      const userData = userDoc.data();
      if (userData && userData.fcmToken && userData.isActive !== false) {
        tokens.push(userData.fcmToken);
        tokenToUid.set(userData.fcmToken, userDoc.id);
      }
    }
  }

  if (tokens.length === 0) {
    console.log(`Favorited users found (${userIds.size}), but none have active FCM tokens.`);
    return { status: 'completed', notifiedCount: 0 };
  }

  // 4. Construct the rich push notification payload
  const typeLabel = (afterData.type || 'Incident').toUpperCase();
  const title = `⚠️ Alerte Ligne ${lineCode ? lineCode + ' • ' : ''}${lineName}`;
  const body = `${typeLabel}: ${afterData.description || 'Perturbation en cours sur votre ligne favorite.'}`;

  const message = {
    tokens,
    notification: {
      title,
      body,
    },
    data: {
      screen: '/transport/line-details',
      lineId: String(lineId),
      lineCode: String(lineCode),
      lineName: String(lineName),
      reportId: String(reportId || afterData.id || ''),
      initialTab: 'incidents',
    },
    android: {
      priority: 'high',
      notification: {
        channelId: 'waselni_updates',
        sound: 'default',
        icon: 'ic_launcher',
      },
    },
  };

  // 5. Send multicast push notifications via Firebase Cloud Messaging
  const response = await messaging.sendEachForMulticast(message);
  console.log(`Successfully sent ${response.successCount} push alerts for line ${lineId}`);

  // 6. Clean up invalid/stale tokens
  if (response.failureCount > 0) {
    const cleanups = [];
    response.responses.forEach((resp, idx) => {
      if (!resp.success) {
        const error = resp.error;
        const badToken = tokens[idx];
        const uid = tokenToUid.get(badToken);

        if (
          uid &&
          error &&
          (error.code === 'messaging/invalid-registration-token' ||
            error.code === 'messaging/registration-token-not-registered')
        ) {
          cleanups.push(
            db.collection('users').doc(uid).update({ fcmToken: admin.firestore.FieldValue.delete() })
          );
        }
      }
    });

    if (cleanups.length > 0) {
      await Promise.allSettled(cleanups);
    }
  }

  return {
    status: 'completed',
    notifiedCount: response.successCount,
    failedCount: response.failureCount,
  };
}

/**
 * Pure business logic for processing admin broadcast announcements.
 */
async function processBroadcastNotification({
  broadcastId,
  data,
  db = admin && admin.apps && admin.apps.length ? admin.firestore() : null,
  messaging = admin && admin.apps && admin.apps.length ? admin.messaging() : null,
}) {
  if (!data) {
    return { status: 'skipped', reason: 'no_data' };
  }

  // Prevent reprocessing already processed broadcasts
  if (data.status === 'sent' && data.processedAt) {
    return { status: 'skipped', reason: 'already_processed' };
  }

  const { title, body, audience, lineId } = data;
  if (!title || !body) {
    return { status: 'skipped', reason: 'missing_title_or_body' };
  }

  const tokens = [];
  const tokenToUid = new Map();

  if (audience === 'line' && lineId) {
    const favoritesSnap = await db
      .collectionGroup('favorites')
      .where('targetId', '==', lineId)
      .where('type', '==', 'line')
      .get();

    const userIds = new Set();
    favoritesSnap.forEach((doc) => {
      const parts = doc.ref.path.split('/');
      if (parts.length >= 2 && parts[0] === 'users') {
        userIds.add(parts[1]);
      }
    });

    const userDocs = await Promise.all(
      Array.from(userIds).map((uid) => db.collection('users').doc(uid).get())
    );

    for (const uDoc of userDocs) {
      if (uDoc.exists) {
        const u = uDoc.data();
        if (u && u.fcmToken && u.isActive !== false) {
          tokens.push(u.fcmToken);
          tokenToUid.set(u.fcmToken, uDoc.id);
        }
      }
    }
  } else {
    // General announcement: broadcast to all active users
    const usersSnap = await db.collection('users').get();
    usersSnap.forEach((doc) => {
      const u = doc.data();
      if (u && u.fcmToken && u.isActive !== false) {
        tokens.push(u.fcmToken);
        tokenToUid.set(u.fcmToken, doc.id);
      }
    });
  }

  if (tokens.length === 0) {
    if (db && broadcastId) {
      await db.collection('broadcast_notifications').doc(broadcastId).update({
        successCount: 0,
        failureCount: 0,
        status: 'sent',
        processedAt: new Date(),
      });
    }
    return { status: 'completed', successCount: 0, failureCount: 0 };
  }

  const payload = {
    tokens,
    notification: {
      title: `📢 ${title}`,
      body,
    },
    data: {
      screen: '/notifications',
      broadcastId: broadcastId || '',
      type: 'broadcast',
    },
  };

  const response = await messaging.sendEachForMulticast(payload);

  if (db && broadcastId) {
    await db.collection('broadcast_notifications').doc(broadcastId).update({
      successCount: response.successCount,
      failureCount: response.failureCount,
      status: 'sent',
      processedAt: new Date(),
    });
  }

  return {
    status: 'completed',
    successCount: response.successCount,
    failureCount: response.failureCount,
  };
}

/**
 * Cloud Function triggered on incident reports write.
 * Whenever an admin approves a report, alerts all users who favorited that line.
 */
if (functions) {
  exports.sendIncidentAlertToFavorites = functions.firestore
    .document('reports/{reportId}')
    .onWrite(async (change, context) => {
      const beforeData = change.before.exists ? change.before.data() : null;
      const afterData = change.after.exists ? change.after.data() : null;

      return processIncidentAlert({
        reportId: context.params.reportId,
        beforeData,
        afterData,
        db: admin.firestore(),
        messaging: admin.messaging(),
      });
    });

  exports.sendAdminBroadcastNotification = functions.firestore
    .document('broadcast_notifications/{broadcastId}')
    .onCreate(async (snap, context) => {
      const data = snap.data();
      return processBroadcastNotification({
        broadcastId: context.params.broadcastId,
        data,
        db: admin.firestore(),
        messaging: admin.messaging(),
      });
    });
}

module.exports = {
  processIncidentAlert,
  processBroadcastNotification,
  sendIncidentAlertToFavorites: exports.sendIncidentAlertToFavorites,
  sendAdminBroadcastNotification: exports.sendAdminBroadcastNotification,
};
