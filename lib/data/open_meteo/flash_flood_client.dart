import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/domain/flood_thresholds.dart';

/// Samples precipitation at 5 upstream points and user's ground elevation
/// to estimate flash-flood risk.
///
/// See [upstreamPoints] in flood_thresholds.dart for the algorithm rationale.
class FlashFloodClient {
  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _elevationUrl = 'https://api.open-meteo.com/v1/elevation';

  final http.Client _http;
  FlashFloodClient({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  Future<FlashFloodAssessment> assess(PinnedLocation location) async {
    final points = upstreamPoints(location);
    final now = DateTime.now();

    // 1. Batch elevation check — one request for user + all upstream points
    final allLats = [location.latitude, ...points.map((p) => p.lat)];
    final allLons = [location.longitude, ...points.map((p) => p.lon)];
    final elevations = await _fetchElevations(allLats, allLons);

    final userElev = elevations?.first;
    final upstreamElevs = elevations?.skip(1).toList();

    // 2. Fetch precipitation for each upstream point in parallel
    final precipResults = await Future.wait(
      points.map((p) => _fetchPrecip(p.lat, p.lon)),
    );

    // 3. Build UpstreamPoint list
    final upstreamPointModels = <UpstreamPoint>[];
    double maxPrecip6h = 0;
    String? triggerLabel;

    for (int i = 0; i < points.length; i++) {
      final elev = upstreamElevs?[i];
      final hourlyPrecip = precipResults[i];

      final p6h = hourlyPrecip != null
          ? maxRollingPrecip(_upcomingHours(hourlyPrecip, now), 6)
          : null;
      final p12h = hourlyPrecip != null
          ? maxRollingPrecip(_upcomingHours(hourlyPrecip, now), 12)
          : null;

      final point = UpstreamPoint(
        label: points[i].label,
        latitude: points[i].lat,
        longitude: points[i].lon,
        elevationM: elev,
        precip6hMax: p6h,
        precip12hMax: p12h,
      );
      upstreamPointModels.add(point);

      if ((p6h ?? 0) > maxPrecip6h) {
        maxPrecip6h = p6h ?? 0;
        if (maxPrecip6h >= 50) triggerLabel = points[i].label;
      }
    }

    return FlashFloodAssessment(
      location: location,
      fetchedAt: now,
      userElevationM: userElev,
      upstreamPoints: upstreamPointModels,
      maxUpstreamPrecip6h: maxPrecip6h,
      triggerPointLabel: triggerLabel,
    );
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  Future<List<double>?> _fetchElevations(
      List<double> lats, List<double> lons) async {
    try {
      final uri = Uri.parse(_elevationUrl).replace(queryParameters: {
        'latitude': lats.map((v) => v.toStringAsFixed(4)).join(','),
        'longitude': lons.map((v) => v.toStringAsFixed(4)).join(','),
      });
      final res = await _http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final raw = body['elevation'] as List?;
      return raw?.map((e) => (e as num).toDouble()).toList();
    } catch (_) {
      return null;
    }
  }

  /// Returns hourly precipitation for the next 48 h, or null on error.
  Future<_HourlyPrecip?> _fetchPrecip(double lat, double lon) async {
    try {
      final uri = Uri.parse(_forecastUrl).replace(queryParameters: {
        'latitude': lat.toStringAsFixed(4),
        'longitude': lon.toStringAsFixed(4),
        'hourly': 'precipitation',
        'forecast_days': '2',
        'timezone': 'auto',
      });
      final res = await _http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final hourly = body['hourly'] as Map<String, dynamic>?;
      if (hourly == null) return null;

      final times = (hourly['time'] as List).cast<String>();
      final precip = hourly['precipitation'] as List;
      return _HourlyPrecip(
        times: times.map(DateTime.parse).toList(),
        values: precip.map((v) => (v as num?)?.toDouble() ?? 0.0).toList(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Extracts hourly precip values starting from the current hour.
  List<double> _upcomingHours(_HourlyPrecip data, DateTime now) {
    final start = DateTime(now.year, now.month, now.day, now.hour);
    final result = <double>[];
    for (int i = 0; i < data.times.length; i++) {
      if (!data.times[i].isBefore(start)) {
        result.add(data.values[i]);
      }
    }
    return result;
  }
}

class _HourlyPrecip {
  final List<DateTime> times;
  final List<double> values;
  const _HourlyPrecip({required this.times, required this.values});
}
