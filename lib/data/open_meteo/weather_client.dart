import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:hifazat/data/hazard_source.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/data/models/weather_data.dart';

class OpenMeteoWeatherClient implements WeatherSource {
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  final http.Client _http;
  OpenMeteoWeatherClient({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  @override
  String get id => 'open_meteo_weather';

  @override
  String get attributionName => 'Open-Meteo';

  @override
  String get attributionUrl => 'https://open-meteo.com';

  @override
  Future<WeatherData> fetchWeather(PinnedLocation location) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': location.latitude.toStringAsFixed(4),
      'longitude': location.longitude.toStringAsFixed(4),
      'current': 'temperature_2m,apparent_temperature',
      // Phase 3: hourly apparent_temperature feeds the Heat detail chart
      'hourly': 'apparent_temperature',
      'forecast_days': '1',
      'timezone': 'auto',
    });

    final response = await _http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Weather API error ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final current = body['current'] as Map<String, dynamic>;

    // Parse hourly apparent temperature (nulls skipped)
    final hourlyPoints = <HourlyHeatPoint>[];
    final hourly = body['hourly'] as Map<String, dynamic>?;
    if (hourly != null) {
      final times = (hourly['time'] as List).cast<String>();
      final temps = hourly['apparent_temperature'] as List;
      for (int i = 0; i < times.length; i++) {
        final t = temps[i];
        if (t == null) continue;
        hourlyPoints.add(HourlyHeatPoint(
          time: DateTime.parse(times[i]),
          apparentTempC: (t as num).toDouble(),
        ));
      }
    }

    return WeatherData(
      location: location,
      fetchedAt: DateTime.now(),
      measurementTime: DateTime.parse(current['time'] as String),
      temperatureCelsius: (current['temperature_2m'] as num).toDouble(),
      apparentTemperatureCelsius:
          (current['apparent_temperature'] as num).toDouble(),
      hourlyApparentTemps: hourlyPoints,
    );
  }
}
