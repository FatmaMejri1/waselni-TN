import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/features/map/data/weather_service.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('WeatherService', () {
    late _MockDio mockDio;
    late WeatherService sut;

    setUp(() {
      mockDio = _MockDio();
      sut = WeatherService(dio: mockDio);
    });

    test('getWeather parses temperature, weather code and wind speed', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(),
          statusCode: 200,
          data: {
            'current': {
              'temperature_2m': 24.5,
              'weather_code': 1,
              'wind_speed_10m': 15.3,
            },
          },
        ),
      );

      final result = await sut.getWeather(latitude: 36.8, longitude: 10.18);

      expect(result.temperature, 24.5);
      expect(result.weatherCode, 1);
      expect(result.windSpeed, 15.3);
      expect(result.emoji, '⛅');
      expect(result.description, 'Partiellement nuageux');
    });

    test('WeatherData.description maps codes correctly', () {
      expect(WeatherData(temperature: 20, weatherCode: 0, windSpeed: 5).emoji, '☀️');
      expect(WeatherData(temperature: 20, weatherCode: 61, windSpeed: 5).emoji, '🌧️');
      expect(WeatherData(temperature: 20, weatherCode: 95, windSpeed: 5).emoji, '⛈️');
    });
  });
}

