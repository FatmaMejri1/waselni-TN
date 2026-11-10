import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_service.dart';
import '../../features/notifications/data/notification_database.dart';
import '../../features/notifications/domain/notification_model.dart';
import '../constants/firestore_paths.dart';
import 'auth_provider.dart';

/// Provides the full list of notifications from local database / store.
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
    // Watch authState so this notifier initializes as soon as a user signs in.
    final authUser = ref.watch(authStateProvider).asData?.value;

    // Register as the FCM foreground callback so the badge refreshes live.
    NotificationService.onNotificationReceived = _onFcmReceived;

    if (authUser != null) {
      _listenToFirestoreBroadcasts();
    }

    // Dispose when the provider is removed or recomputed.
    ref.onDispose(() {
      _broadcastSub?.cancel();
      NotificationService.onNotificationReceived = null;
    });

    return NotificationDatabase.instance.getAll();
  }

  void _onFcmReceived() {
    // Re-build the state from storage after an FCM message is saved.
    ref.invalidateSelf();
  }

  /// Reloads notifications from local store.
  Future<void> refresh() => ref.refresh(notificationsProvider.future);

  /// Marks a notification as read and refreshes state.
  Future<void> markAsRead(String id) async {
    await NotificationDatabase.instance.markAsRead(id);
    ref.invalidateSelf();
  }

  /// Deletes a notification and refreshes state.
  Future<void> delete(String id) async {
    await NotificationDatabase.instance.delete(id);
    ref.invalidateSelf();
  }

  /// Listens to Firestore `broadcast_notifications` collection and stores
  /// administrative announcements locally so they appear in real-time in the
  /// notification centre and update the top bell badge — on Web, Android, iOS,
  /// even when FCM background push is unavailable.
  void _listenToFirestoreBroadcasts() {
    _broadcastSub?.cancel();

    _broadcastSub = FirebaseFirestore.instance
        .collection(FirestorePaths.broadcastNotifications)
        .orderBy('sentAt', descending: true)
        .limit(50)
        .snapshots()
        .listen(
      (snapshot) async {
        bool saved = false;

        for (final change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.removed) continue;

          final data = change.doc.data();
          if (data == null) continue;

          final id = 'broadcast_${change.doc.id}';
          final title = (data['title'] as String?) ?? '';
          final body = (data['body'] as String?) ?? '';
          if (title.isEmpty && body.isEmpty) continue;

          // If the user previously deleted this notification, don't re-add it.
          if (await NotificationDatabase.instance.isDeleted(id)) continue;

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
      onError: (error) {
        debugPrint('Firestore broadcast notification listener error: $error');
      },
    );
  }
}
