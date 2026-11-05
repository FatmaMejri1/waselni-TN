import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/map/data/weather_service.dart';

/// Singleton [WeatherService] instance.
final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService();
});

/// Fetches weather for a given (latitude, longitude) pair.
/// Results are cached by Riverpod per unique (lat, lng) until disposed.
final weatherProvider =
    FutureProvider.family<WeatherData, ({double lat, double lng})>(
  (ref, coords) async {
    final service = ref.watch(weatherServiceProvider);
    return service.getWeather(
      latitude: coords.lat,
      longitude: coords.lng,
    );
  },
);

