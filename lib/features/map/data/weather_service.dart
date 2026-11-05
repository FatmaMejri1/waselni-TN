import 'package:dio/dio.dart';

/// Weather data returned from Open-Meteo for a station location.
class WeatherData {
  final double temperature; // °C
  final int weatherCode; // WMO weather code
  final double windSpeed; // km/h

  const WeatherData({
    required this.temperature,
    required this.weatherCode,
    required this.windSpeed,
  });

  /// Human-readable description of the WMO weather code.
  String get description {
    if (weatherCode == 0) return 'Ciel dégagé';
    if (weatherCode <= 2) return 'Partiellement nuageux';
    if (weatherCode == 3) return 'Couvert';
    if (weatherCode <= 49) return 'Brouillard';
    if (weatherCode <= 59) return 'Bruine';
    if (weatherCode <= 69) return 'Pluie';
    if (weatherCode <= 79) return 'Neige';
    if (weatherCode <= 82) return 'Averses';
    if (weatherCode <= 99) return 'Orage';
    return 'Inconnu';
  }

  /// Matching icon for the weather code.
  String get emoji {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 2) return '⛅';
    if (weatherCode == 3) return '☁️';
    if (weatherCode <= 49) return '🌫️';
    if (weatherCode <= 69) return '🌧️';
    if (weatherCode <= 79) return '❄️';
    if (weatherCode <= 82) return '🌦️';
    if (weatherCode <= 99) return '⛈️';
    return '🌡️';
  }
}

/// Service to fetch weather from Open-Meteo (free, no API key required).
class WeatherService {
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  final Dio _dio;

  WeatherService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  Future<WeatherData> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _baseUrl,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,weather_code,wind_speed_10m',
        'wind_speed_unit': 'kmh',
        'timezone': 'Africa/Tunis',
      },
    );

    final current =
        response.data?['current'] as Map<String, dynamic>? ?? {};

    return WeatherData(
      temperature: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      weatherCode: (current['weather_code'] as num?)?.toInt() ?? 0,
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
    );
  }
}

