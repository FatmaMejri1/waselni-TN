import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/weather_service.dart';

/// Singleton [WeatherService] instance.
final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService();
});

/// Fetches weather for a given (latitude, longitude) pair.
/// Cached by Riverpod until the provider is disposed.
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
