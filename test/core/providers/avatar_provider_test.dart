import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waselni/core/providers/avatar_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AvatarNotifier', () {
    test('initial state defaults to initial avatar', () {
      final container = ProviderContainer(
        overrides: [
          avatarProvider.overrideWith(() => AvatarNotifier('avatar_bus')),
        ],
      );

      expect(container.read(avatarProvider), 'avatar_bus');
    });

    test('setAvatar updates state and persists to SharedPreferences', () async {
      final container = ProviderContainer(
        overrides: [
          avatarProvider.overrideWith(() => AvatarNotifier('avatar_bus')),
        ],
      );

      await container.read(avatarProvider.notifier).setAvatar('avatar_metro');

      expect(container.read(avatarProvider), 'avatar_metro');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_user_avatar'), 'avatar_metro');
    });

    test('TravelerAvatar.getById returns preset or fallback', () {
      final bus = TravelerAvatar.getById('avatar_bus');
      expect(bus.icon, Icons.directions_bus_rounded);

      final fallback = TravelerAvatar.getById('unknown_avatar_id');
      expect(fallback.id, 'avatar_bus');
    });
  });
}

