import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../domain/notification_model.dart';

class NotificationDatabase {
  NotificationDatabase._();

  static final NotificationDatabase instance = NotificationDatabase._();

  static const String _table = 'notifications';
  static const int _databaseVersion = 1;
  static const String _webStorageKey = 'waselni_notifications_store_v1';
  static const String _deletedStorageKey = 'waselni_notifications_deleted_ids';

  Database? _database;

  // In-memory cache used for web and as a fallback
  final Map<String, NotificationModel> _memoryStore = {};
  final Set<String> _deletedIds = {};
  bool _webLoaded = false;

  Future<void> _ensureWebLoaded() async {
    if (_webLoaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final deleted = prefs.getStringList(_deletedStorageKey) ?? [];
      _deletedIds.addAll(deleted);

      final rawList = prefs.getStringList(_webStorageKey) ?? [];
      _memoryStore.clear();
      for (final raw in rawList) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          final model = NotificationModel.fromMap(map);
          _memoryStore[model.id] = model;
        } catch (_) {}
      }
      _webLoaded = true;
    } catch (_) {
      _webLoaded = true;
    }
  }

  Future<void> _persistWeb() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list =
          _memoryStore.values.map((n) => jsonEncode(n.toMap())).toList();
      await prefs.setStringList(_webStorageKey, list);
      await prefs.setStringList(_deletedStorageKey, _deletedIds.toList());
    } catch (_) {}
  }

  Future<Database?> _getDatabaseSafely() async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;

    try {
      final databasesPath = await getDatabasesPath();
      final path = p.join(databasesPath, 'waselni_notifications.db');

      _database = await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_table (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              body TEXT NOT NULL,
              receivedAt TEXT NOT NULL,
              isRead INTEGER NOT NULL DEFAULT 0,
              targetScreen TEXT NOT NULL DEFAULT '/home'
            )
          ''');
        },
      );
      return _database!;
    } catch (_) {
      // Fallback to in-memory / SharedPreferences when SQLite is unavailable
      return null;
    }
  }

  /// Returns true if this notification was previously deleted by the user.
  Future<bool> isDeleted(String id) async {
    await _ensureWebLoaded();
    return _deletedIds.contains(id);
  }

  Future<void> save(NotificationModel notification) async {
    await _ensureWebLoaded();
    if (_deletedIds.contains(notification.id)) {
      return;
    }

    final db = await _getDatabaseSafely();
    if (db != null) {
      await db.insert(_table, {
        ...notification.toMap(),
        'isRead': notification.isRead ? 1 : 0,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      _memoryStore[notification.id] = notification;
      await _persistWeb();
    }
  }

  Future<List<NotificationModel>> getAll() async {
    await _ensureWebLoaded();
    final db = await _getDatabaseSafely();

    if (db != null) {
      try {
        final rows = await db.query(_table, orderBy: 'receivedAt DESC');
        return rows.map((row) {
          return NotificationModel.fromMap(
              {...row, 'isRead': row['isRead'] == 1});
        }).toList();
      } catch (_) {
        // Fallback to memory store if query fails
      }
    }

    final list = _memoryStore.values.toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    return list;
  }

  Future<void> markAsRead(String id) async {
    await _ensureWebLoaded();
    final db = await _getDatabaseSafely();

    if (db != null) {
      try {
        await db
            .update(_table, {'isRead': 1}, where: 'id = ?', whereArgs: [id]);
      } catch (_) {}
    }

    final existing = _memoryStore[id];
    if (existing != null) {
      _memoryStore[id] = existing.copyWith(isRead: true);
      await _persistWeb();
    }
  }

  Future<void> delete(String id) async {
    await _ensureWebLoaded();
    _deletedIds.add(id);

    final db = await _getDatabaseSafely();
    if (db != null) {
      try {
        await db.delete(_table, where: 'id = ?', whereArgs: [id]);
      } catch (_) {}
    }

    _memoryStore.remove(id);
    await _persistWeb();
  }

  Future<int> getUnreadCount() async {
    await _ensureWebLoaded();
    final db = await _getDatabaseSafely();

    if (db != null) {
      try {
        final result = await db.rawQuery(
          'SELECT COUNT(*) as count FROM $_table WHERE isRead = 0',
        );
        return Sqflite.firstIntValue(result) ?? 0;
      } catch (_) {}
    }

    return _memoryStore.values.where((n) => !n.isRead).length;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
    _memoryStore.clear();
    _webLoaded = false;
  }
}
