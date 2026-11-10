import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_service.dart';
import '../../features/notifications/data/notification_database.dart';
import '../../features/notifications/domain/notification_model.dart';
import '../constants/firestore_paths.dart';

/// Provides the full list of notifications from local SQLite.
/// Notifies listeners whenever a notification is added, read or deleted.
final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<NotificationModel>>(
  NotificationsNotifier.new,
);

/// Derived provider: count of unread notifications (drives the bell badge).
final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).maybeWhen(
        data: (list) => list.where((n) => !n.isRead).length,
        orElse: () => 0,
      );
});

class NotificationsNotifier
    extends AsyncNotifier<List<NotificationModel>> {
  StreamSubscription<QuerySnapshot>? _broadcastSub;

  @override
  Future<List<NotificationModel>> build() async {
    // Register as the FCM foreground callback so the badge refreshes live.
    NotificationService.onNotificationReceived = _onFcmReceived;

    _listenToFirestoreBroadcasts();

    // Dispose when the provider is removed.
    ref.onDispose(() {
      _broadcastSub?.cancel();
      NotificationService.onNotificationReceived = null;
    });

    return NotificationDatabase.instance.getAll();
  }

  void _onFcmReceived() {
    // Re-build the state from SQLite after an FCM message is saved.
    ref.invalidateSelf();
  }

  /// Reloads notifications from SQLite.
  Future<void> refresh() => ref.refresh(notificationsProvider.future);

  /// Marks a notification as read in SQLite and refreshes state.
  Future<void> markAsRead(String id) async {
    await NotificationDatabase.instance.markAsRead(id);
    ref.invalidateSelf();
  }

  /// Deletes a notification from SQLite and refreshes state.
  Future<void> delete(String id) async {
    await NotificationDatabase.instance.delete(id);
    ref.invalidateSelf();
  }

  /// Listens to Firestore `broadcast_notifications` collection and stores
  /// newly approved broadcasts as local notifications so they always appear
  /// in the notification centre — even when FCM push is unavailable (web,
  /// emulator, background restrictions, etc.).
  void _listenToFirestoreBroadcasts() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _broadcastSub = FirebaseFirestore.instance
        .collection(FirestorePaths.broadcastNotifications)
        .where('status', isEqualTo: 'sent')
        .orderBy('sentAt', descending: true)
        .limit(50)
        .snapshots()
        .listen(
      (snapshot) async {
        bool saved = false;

        for (final change in snapshot.docChanges) {
          if (change.type != DocumentChangeType.added) continue;

          final data = change.doc.data();
          if (data == null) continue;

          final id = 'broadcast_${change.doc.id}';
          final title = (data['title'] as String?) ?? '';
          final body = (data['body'] as String?) ?? '';
          if (title.isEmpty && body.isEmpty) continue;

          // Avoid duplicate saves
          final existing = await NotificationDatabase.instance.getAll();
          if (existing.any((n) => n.id == id)) continue;

          await NotificationDatabase.instance.save(
            NotificationModel(
              id: id,
              title: '📢 $title',
              body: body,
              receivedAt:
                  (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              targetScreen: '/notifications',
            ),
          );
          saved = true;
        }

        if (saved) {
          ref.invalidateSelf();
        }
      },
      onError: (_) {
        // Silent — broadcast listener is best-effort.
      },
    );
  }
}
