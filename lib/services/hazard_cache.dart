import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:hifazat/data/models/air_quality_data.dart';
import 'package:hifazat/data/models/drought_data.dart';
import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/data/models/weather_data.dart';

// Hourly arrays are omitted from the cache (too large).
// Cached copies reconstruct minimal models with the key scalars only.

class HazardCache {
  static const _kAqi = 'cache_v1_aqi';
  static const _kWeather = 'cache_v1_weather';
  static const _kFlood = 'cache_v1_flood';
  static const _kDrought = 'cache_v1_drought';

  // ── Air Quality ─────────────────────────────────────────────────────────────

  static Future<void> saveAqi(AirQualityData d) => _put(_kAqi, {
        'at': d.fetchedAt.millisecondsSinceEpoch,
        'aqi': d.currentAqi,
        'pm25': d.currentPm25,
        'pm10': d.currentPm10,
        ..._locFields(d.location),
      });

  static Future<AirQualityData?> loadAqi() async {
    final j = await _get(_kAqi);
    if (j == null) return null;
    return AirQualityData(
      location: _loc(j),
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
      currentAqi: j['aqi'] as int,
      currentPm25: (j['pm25'] as num).toDouble(),
      currentPm10: (j['pm10'] as num).toDouble(),
      hourlyPoints: const [],
    );
  }

  // ── Weather ──────────────────────────────────────────────────────────────────

  static Future<void> saveWeather(WeatherData d) => _put(_kWeather, {
        'at': d.fetchedAt.millisecondsSinceEpoch,
        'mt': d.measurementTime.millisecondsSinceEpoch,
        'temp': d.temperatureCelsius,
        'atemp': d.apparentTemperatureCelsius,
        ..._locFields(d.location),
      });

  static Future<WeatherData?> loadWeather() async {
    final j = await _get(_kWeather);
    if (j == null) return null;
    return WeatherData(
      location: _loc(j),
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
      measurementTime: DateTime.fromMillisecondsSinceEpoch(j['mt'] as int),
      temperatureCelsius: (j['temp'] as num).toDouble(),
      apparentTemperatureCelsius: (j['atemp'] as num).toDouble(),
    );
  }

  // ── Riverine Flood ───────────────────────────────────────────────────────────

  static Future<void> saveFlood(RiverineFloodData d) => _put(_kFlood, {
        'at': d.fetchedAt.millisecondsSinceEpoch,
        'peak': d.peakForecastDischarge,
        'hasReach': d.hasRiverReachData,
        'histMax': d.historicalMaxDischarge,
        ..._locFields(d.location),
      });

  static Future<RiverineFloodData?> loadFlood() async {
    final j = await _get(_kFlood);
    if (j == null) return null;
    return RiverineFloodData(
      location: _loc(j),
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
      forecast: const [],
      peakForecastDischarge: (j['peak'] as num).toDouble(),
      hasRiverReachData: j['hasReach'] as bool? ?? false,
      historicalMaxDischarge: (j['histMax'] as num?)?.toDouble(),
    );
  }

  // ── Drought ──────────────────────────────────────────────────────────────────

  static Future<void> saveDrought(DroughtData d) => _put(_kDrought, {
        'at': d.fetchedAt.millisecondsSinceEpoch,
        'recent': d.recentPrecipMm,
        'forecast': d.forecastPrecipMm,
        'baseline': d.baselineMm,
        'level': d.level.index,
        ..._locFields(d.location),
      });

  static Future<DroughtData?> loadDrought() async {
    final j = await _get(_kDrought);
    if (j == null) return null;
    return DroughtData(
      location: _loc(j),
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
      recentPrecipMm: (j['recent'] as num).toDouble(),
      forecastPrecipMm: (j['forecast'] as num).toDouble(),
      baselineMm: (j['baseline'] as num).toDouble(),
      level: DroughtLevel.values[j['level'] as int],
    );
  }

  // ── Internal helpers ─────────────────────────────────────────────────────────

  static Map<String, dynamic> _locFields(PinnedLocation l) => {
        'n': l.name,
        'a': l.adminArea,
        'c': l.country,
        'lat': l.latitude,
        'lon': l.longitude,
      };

  static PinnedLocation _loc(Map<String, dynamic> j) => PinnedLocation(
        name: j['n'] as String,
        adminArea: j['a'] as String?,
        country: j['c'] as String?,
        latitude: (j['lat'] as num).toDouble(),
        longitude: (j['lon'] as num).toDouble(),
      );

  static Future<void> _put(String key, Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(data));
    } catch (_) {}
  }

  static Future<Map<String, dynamic>?> _get(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final s = prefs.getString(key);
      if (s == null) return null;
      return jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}

/// Returns true when [fetchedAt] is older than 60 minutes.
bool isStale(DateTime fetchedAt) =>
    DateTime.now().difference(fetchedAt).inMinutes > 60;
