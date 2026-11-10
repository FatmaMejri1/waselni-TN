const test = require('node:test');
const assert = require('node:assert');
const { processBroadcastNotification } = require('../index');

test('Cloud Function: processBroadcastNotification', async (t) => {
  await t.test('skips if data is missing or title/body is empty', async () => {
    const result1 = await processBroadcastNotification({
      broadcastId: 'b_1',
      data: null,
    });
    assert.strictEqual(result1.status, 'skipped');
    assert.strictEqual(result1.reason, 'no_data');

    const result2 = await processBroadcastNotification({
      broadcastId: 'b_2',
      data: { title: '', body: 'Sample message' },
    });
    assert.strictEqual(result2.status, 'skipped');
    assert.strictEqual(result2.reason, 'missing_title_or_body');
  });

  await t.test('skips already processed broadcasts', async () => {
    const result = await processBroadcastNotification({
      broadcastId: 'b_3',
      data: {
        title: 'Annonce',
        body: 'Message',
        status: 'sent',
        processedAt: new Date(),
      },
    });
    assert.strictEqual(result.status, 'skipped');
    assert.strictEqual(result.reason, 'already_processed');
  });

  await t.test('sends general broadcast to all active users with FCM tokens', async () => {
    let updatedBroadcastData = null;
    let sentPayload = null;

    const mockDb = {
      collection(name) {
        if (name === 'users') {
          return {
            async get() {
              return [
                {
                  id: 'u1',
                  data: () => ({ fcmToken: 'token_1', isActive: true }),
                },
                {
                  id: 'u2',
                  data: () => ({ fcmToken: 'token_2', isActive: true }),
                },
                {
                  id: 'u3',
                  data: () => ({ fcmToken: null, isActive: true }),
                },
                {
                  id: 'u4',
                  data: () => ({ fcmToken: 'token_4', isActive: false }),
                },
              ];
            },
          };
        }
        if (name === 'broadcast_notifications') {
          return {
            doc(id) {
              return {
                async update(fields) {
                  updatedBroadcastData = fields;
                },
              };
            },
          };
        }
        return {};
      },
    };

    const mockMessaging = {
      async sendEachForMulticast(payload) {
        sentPayload = payload;
        return {
          successCount: 2,
          failureCount: 0,
          responses: [{ success: true }, { success: true }],
        };
      },
    };

    const result = await processBroadcastNotification({
      broadcastId: 'b_general',
      data: {
        title: 'Maintenance nocturne',
        body: 'Le réseau sera interrompu à partir de 23h.',
        audience: 'all',
        status: 'pending',
      },
      db: mockDb,
      messaging: mockMessaging,
    });

    assert.strictEqual(result.status, 'completed');
    assert.strictEqual(result.successCount, 2);
    assert.strictEqual(result.failureCount, 0);

    assert.ok(sentPayload);
    assert.deepStrictEqual(sentPayload.tokens, ['token_1', 'token_2']);
    assert.strictEqual(sentPayload.notification.title, '📢 Maintenance nocturne');
    assert.strictEqual(sentPayload.notification.body, 'Le réseau sera interrompu à partir de 23h.');

    assert.ok(updatedBroadcastData);
    assert.strictEqual(updatedBroadcastData.successCount, 2);
    assert.strictEqual(updatedBroadcastData.failureCount, 0);
    assert.strictEqual(updatedBroadcastData.status, 'sent');
  });

  await t.test('sends targeted broadcast to users who favorited a specific line', async () => {
    let sentPayload = null;

    const mockDb = {
      collection(name) {
        if (name === 'users') {
          return {
            doc(uid) {
              return {
                async get() {
                  if (uid === 'user_fav_1') {
                    return {
                      exists: true,
                      id: uid,
                      data: () => ({ fcmToken: 'token_fav_1', isActive: true }),
                    };
                  }
                  return { exists: false };
                },
              };
            },
          };
        }
        if (name === 'broadcast_notifications') {
          return {
            doc() {
              return {
                async update() {},
              };
            },
          };
        }
        return {};
      },
      collectionGroup(name) {
        assert.strictEqual(name, 'favorites');
        return {
          where(field, op, val) {
            return {
              where(f2, op2, val2) {
                return {
                  async get() {
                    return [
                      {
                        ref: { path: 'users/user_fav_1/favorites/fav_1' },
                        data: () => ({ targetId: 'line_metro_1', type: 'line' }),
                      },
                    ];
                  },
                };
              },
            };
          },
        };
      },
    };

    const mockMessaging = {
      async sendEachForMulticast(payload) {
        sentPayload = payload;
        return {
          successCount: 1,
          failureCount: 0,
          responses: [{ success: true }],
        };
      },
    };

    const result = await processBroadcastNotification({
      broadcastId: 'b_line',
      data: {
        title: 'Perturbation Ligne 1',
        body: 'Retard de 15 min suite à incident technique.',
        audience: 'line',
        lineId: 'line_metro_1',
        status: 'pending',
      },
      db: mockDb,
      messaging: mockMessaging,
    });

    assert.strictEqual(result.status, 'completed');
    assert.strictEqual(result.successCount, 1);
    assert.deepStrictEqual(sentPayload.tokens, ['token_fav_1']);
    assert.strictEqual(sentPayload.notification.title, '📢 Perturbation Ligne 1');
  });
});

