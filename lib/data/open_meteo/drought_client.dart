import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:hifazat/data/models/drought_data.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/domain/drought_thresholds.dart';

class DroughtClient {
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  final http.Client _http;
  DroughtClient({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  Future<DroughtData> fetchDrought(PinnedLocation location) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': location.latitude.toStringAsFixed(4),
      'longitude': location.longitude.toStringAsFixed(4),
      'daily': 'precipitation_sum',
      'past_days': '30',
      'forecast_days': '7',
      'timezone': 'auto',
    });

    final response = await _http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Drought API error ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final daily = body['daily'] as Map<String, dynamic>?;
    final times = (daily?['time'] as List?)?.cast<String>() ?? [];
    final precip = daily?['precipitation_sum'] as List? ?? [];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    double recentMm = 0;
    double forecastMm = 0;

    for (int i = 0; i < times.length; i++) {
      final v = precip[i];
      if (v == null) continue;
      final date = DateTime.parse(times[i]);
      final mm = (v as num).toDouble();
      if (date.isBefore(today)) {
        recentMm += mm;
      } else {
        forecastMm += mm;
      }
    }

    final baseline = seasonalBaseline30d(now);
    return DroughtData(
      location: location,
      fetchedAt: now,
      recentPrecipMm: recentMm,
      forecastPrecipMm: forecastMm,
      baselineMm: baseline,
      level: droughtLevelFor(recentMm: recentMm, baselineMm: baseline),
    );
  }
}
