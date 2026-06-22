import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:hifazat/data/hazard_source.dart';
import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/data/models/pinned_location.dart';

/// Open-Meteo GloFAS riverine flood client.
///
/// **Flood Hub seam**: To swap this out for Google Flood Hub when API access
/// is granted, create a class that implements [FloodSource] and pass it to
/// [floodSourceProvider] in providers.dart — one line change.
/// No UI or domain code needs to change.
class OpenMeteoFloodClient implements FloodSource {
  static const _baseUrl = 'https://flood-api.open-meteo.com/v1/flood';

  final http.Client _http;
  OpenMeteoFloodClient({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  @override
  String get id => 'open_meteo_flood';

  @override
  String get attributionName => 'Open-Meteo / GloFAS';

  @override
  String get attributionUrl => 'https://open-meteo.com';

  @override
  Future<RiverineFloodData> fetchFlood(PinnedLocation location) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': location.latitude.toStringAsFixed(4),
      'longitude': location.longitude.toStringAsFixed(4),
      'daily': 'river_discharge,river_discharge_mean,river_discharge_max',
      'past_days': '7',
      'forecast_days': '7',
    });

    final response = await _http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Flood API error ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final daily = body['daily'] as Map<String, dynamic>?;

    // If GloFAS has no river reach for this point the API returns empty arrays
    if (daily == null) {
      return RiverineFloodData(
        location: location,
        fetchedAt: DateTime.now(),
        forecast: const [],
        peakForecastDischarge: 0,
        hasRiverReachData: false,
      );
    }

    final times = (daily['time'] as List?)?.cast<String>() ?? [];
    final rawDischarge = daily['river_discharge'] as List? ?? [];
    final rawMean = daily['river_discharge_mean'] as List?;
    final rawMax = daily['river_discharge_max'] as List?;

    if (rawDischarge.isEmpty || rawDischarge.every((v) => v == null)) {
      return RiverineFloodData(
        location: location,
        fetchedAt: DateTime.now(),
        forecast: const [],
        peakForecastDischarge: 0,
        hasRiverReachData: false,
      );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final historical = <DailyDischargePoint>[];
    final forecast = <DailyDischargePoint>[];

    for (int i = 0; i < times.length; i++) {
      final v = rawDischarge[i];
      if (v == null) continue;
      final date = DateTime.parse(times[i]);
      final point = DailyDischargePoint(
        date: date,
        dischargeCubicMPS: (v as num).toDouble(),
      );
      if (date.isBefore(today)) {
        historical.add(point);
      } else {
        forecast.add(point);
      }
    }

    double peak = 0;
    int? peakIdx;
    for (int i = 0; i < forecast.length; i++) {
      if (forecast[i].dischargeCubicMPS > peak) {
        peak = forecast[i].dischargeCubicMPS;
        peakIdx = i;
      }
    }

    // Extract scalar historical stats if provided (one value per day in arrays,
    // or may be a single-element array depending on API version).
    double? histMax = _scalarOrNull(rawMax);
    double? histMean = _scalarOrNull(rawMean);

    return RiverineFloodData(
      location: location,
      fetchedAt: DateTime.now(),
      forecast: forecast,
      historical: historical,
      historicalMaxDischarge: histMax,
      historicalMeanDischarge: histMean,
      peakForecastDischarge: peak,
      peakForecastDayIndex: peakIdx,
      hasRiverReachData: true,
    );
  }

  /// Returns the max value from a nullable array, or null if unavailable.
  double? _scalarOrNull(List? raw) {
    if (raw == null || raw.isEmpty) return null;
    double? best;
    for (final v in raw) {
      if (v == null) continue;
      final d = (v as num).toDouble();
      if (best == null || d > best) best = d;
    }
    return best;
  }
}
