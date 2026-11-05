import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Represents a selectable traveler avatar in Waselni.
class TravelerAvatar {
  const TravelerAvatar({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final IconData icon;
  final Color color;

  static const List<TravelerAvatar> presets = [
    TravelerAvatar(
      id: 'avatar_bus',
      title: 'Voyageur Bus',
      icon: Icons.directions_bus_rounded,
      color: Colors.blue,
    ),
    TravelerAvatar(
      id: 'avatar_metro',
      title: 'Explorateur Métro',
      icon: Icons.subway_rounded,
      color: Colors.teal,
    ),
    TravelerAvatar(
      id: 'avatar_train',
      title: 'Voyageur Express',
      icon: Icons.train_rounded,
      color: Colors.deepOrange,
    ),
    TravelerAvatar(
      id: 'avatar_commuter',
      title: 'Citadin / Étudiant',
      icon: Icons.backpack_rounded,
      color: Colors.purple,
    ),
    TravelerAvatar(
      id: 'avatar_cyclist',
      title: 'Éco-Voyageur',
      icon: Icons.directions_bike_rounded,
      color: Colors.green,
    ),
    TravelerAvatar(
      id: 'avatar_navigator',
      title: 'Guide Waselni',
      icon: Icons.explore_rounded,
      color: Colors.indigo,
    ),
  ];

  static TravelerAvatar getById(String id) {
    return presets.firstWhere((a) => a.id == id, orElse: () => presets.first);
  }
}

/// Provides and manages the user's selected avatar with persistence.
final avatarProvider = NotifierProvider<AvatarNotifier, String>(
  AvatarNotifier.new,
);

class AvatarNotifier extends Notifier<String> {
  AvatarNotifier([this._initialAvatar = 'avatar_bus']);

  final String _initialAvatar;

  static const String _avatarKey = 'app_user_avatar';

  @override
  String build() {
    return _initialAvatar;
  }

  /// Sets and persists the selected avatar ID.
  Future<void> setAvatar(String avatarId) async {
    state = avatarId;

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_avatarKey, avatarId);
  }
}
