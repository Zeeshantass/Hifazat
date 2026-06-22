import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:hifazat/data/models/geocoding_result.dart';

class OpenMeteoGeocodingClient {
  static const _baseUrl = 'https://geocoding-api.open-meteo.com/v1/search';

  final http.Client _http;
  OpenMeteoGeocodingClient({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  Future<List<GeocodingResult>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'name': trimmed,
      'count': '10',
      'language': 'en',
      'format': 'json',
    });

    final response = await _http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Geocoding API error ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List<dynamic>?;
    if (results == null) return const [];

    return results.map((r) {
      final m = r as Map<String, dynamic>;
      return GeocodingResult(
        name: m['name'] as String,
        adminArea: m['admin1'] as String?,
        country: m['country'] as String?,
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
      );
    }).toList();
  }
}
