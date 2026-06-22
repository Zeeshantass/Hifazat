import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:hifazat/data/hazard_source.dart';
import 'package:hifazat/data/models/air_quality_data.dart';
import 'package:hifazat/data/models/pinned_location.dart';

class OpenMeteoAirQualityClient implements AirQualitySource {
  static const _baseUrl =
      'https://air-quality-api.open-meteo.com/v1/air-quality';

  final http.Client _http;
  OpenMeteoAirQualityClient({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  @override
  String get id => 'open_meteo_air_quality';

  @override
  String get attributionName => 'Open-Meteo';

  @override
  String get attributionUrl => 'https://open-meteo.com';

  @override
  Future<AirQualityData> fetchAirQuality(PinnedLocation location) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': location.latitude.toStringAsFixed(4),
      'longitude': location.longitude.toStringAsFixed(4),
      'hourly': 'pm2_5,pm10,us_aqi',
      'timezone': 'auto',
      'forecast_days': '1',
    });

    final response = await _http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Air quality API error ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final hourly = body['hourly'] as Map<String, dynamic>;

    final times = (hourly['time'] as List).cast<String>();
    final aqiRaw = hourly['us_aqi'] as List;
    final pm25Raw = hourly['pm2_5'] as List;
    final pm10Raw = hourly['pm10'] as List;

    final now = DateTime.now();

    // Build hourly points, skipping null entries
    final points = <HourlyAqiPoint>[];
    for (int i = 0; i < times.length; i++) {
      final aqi = aqiRaw[i];
      final pm25 = pm25Raw[i];
      final pm10 = pm10Raw[i];
      if (aqi == null || pm25 == null || pm10 == null) continue;
      points.add(HourlyAqiPoint(
        time: DateTime.parse(times[i]),
        aqi: (aqi as num).toInt(),
        pm25: (pm25 as num).toDouble(),
        pm10: (pm10 as num).toDouble(),
      ));
    }

    if (points.isEmpty) throw Exception('No air quality data returned');

    // Find the most recent point at or before the current hour
    final current = _currentPoint(points, now) ?? points.last;

    return AirQualityData(
      location: location,
      fetchedAt: now,
      currentAqi: current.aqi,
      currentPm25: current.pm25,
      currentPm10: current.pm10,
      hourlyPoints: points,
    );
  }

  HourlyAqiPoint? _currentPoint(List<HourlyAqiPoint> points, DateTime now) {
    HourlyAqiPoint? best;
    for (final p in points) {
      if (!p.time.isAfter(now)) best = p;
    }
    return best;
  }
}
