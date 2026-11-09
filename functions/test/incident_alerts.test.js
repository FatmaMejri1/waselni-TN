const { test, describe } = require('node:test');
const assert = require('node:assert/strict');
const { processIncidentAlert } = require('../index');

describe('Cloud Function: processIncidentAlert', () => {
  test('skips deleted documents', async () => {
    const result = await processIncidentAlert({
      reportId: 'rep_1',
      beforeData: { id: 'rep_1', status: 'approved' },
      afterData: null,
    });

    assert.equal(result.status, 'skipped');
    assert.equal(result.reason, 'document_deleted');
  });

  test('skips pending (unapproved) incident reports', async () => {
    const result = await processIncidentAlert({
      reportId: 'rep_1',
      beforeData: null,
      afterData: { id: 'rep_1', status: 'pending', lineId: 'line_28' },
    });

    assert.equal(result.status, 'skipped');
    assert.equal(result.reason, 'not_newly_approved');
  });

  test('skips reports that were already approved before', async () => {
    const result = await processIncidentAlert({
      reportId: 'rep_1',
      beforeData: { id: 'rep_1', status: 'approved', lineId: 'line_28' },
      afterData: { id: 'rep_1', status: 'approved', lineId: 'line_28', description: 'Updated' },
    });

    assert.equal(result.status, 'skipped');
    assert.equal(result.reason, 'not_newly_approved');
  });

  test('identifies favorited users and dispatches push alerts when incident is approved', async () => {
    let sentMessage = null;

    // Mock Firestore
    const mockDb = {
      collection: (col) => {
        if (col === 'lines') {
          return {
            doc: (id) => ({
              get: async () => ({
                exists: true,
                data: () => ({ code: '28', name: 'Tunis Marine - Carthage' }),
              }),
            }),
          };
        }
        if (col === 'users') {
          return {
            doc: (uid) => ({
              get: async () => {
                if (uid === 'user_1') {
                  return {
                    id: 'user_1',
                    exists: true,
                    data: () => ({ fcmToken: 'fcm_token_user_1', isActive: true }),
                  };
                }
                if (uid === 'user_2') {
                  return {
                    id: 'user_2',
                    exists: true,
                    data: () => ({ fcmToken: 'fcm_token_user_2', isActive: true }),
                  };
                }
                return { exists: false };
              },
            }),
          };
        }
        return {};
      },
      collectionGroup: (group) => {
        assert.equal(group, 'favorites');
        return {
          where: () => ({
            where: () => ({
              get: async () => ({
                empty: false,
                forEach: (cb) => {
                  cb({ ref: { path: 'users/user_1/favorites/line_28' } });
                  cb({ ref: { path: 'users/user_2/favorites/line_28' } });
                },
              }),
            }),
          }),
        };
      },
    };

    // Mock Messaging
    const mockMessaging = {
      sendEachForMulticast: async (payload) => {
        sentMessage = payload;
        return {
          successCount: payload.tokens.length,
          failureCount: 0,
          responses: payload.tokens.map(() => ({ success: true })),
        };
      },
    };

    const result = await processIncidentAlert({
      reportId: 'rep_1',
      beforeData: { id: 'rep_1', status: 'pending', lineId: 'line_28' },
      afterData: {
        id: 'rep_1',
        status: 'approved',
        lineId: 'line_28',
        type: 'breakdown',
        description: 'Panne de bus bloquant la voie',
      },
      db: mockDb,
      messaging: mockMessaging,
    });

    assert.equal(result.status, 'completed');
    assert.equal(result.notifiedCount, 2);

    assert.ok(sentMessage);
    assert.deepEqual(sentMessage.tokens, ['fcm_token_user_1', 'fcm_token_user_2']);
    assert.match(sentMessage.notification.title, /Alerte Ligne 28/);
    assert.match(sentMessage.notification.body, /Panne de bus/);
    assert.equal(sentMessage.data.screen, '/transport/line-details');
    assert.equal(sentMessage.data.lineId, 'line_28');
    assert.equal(sentMessage.data.initialTab, 'incidents');
  });
});

