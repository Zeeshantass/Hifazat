import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hifazat/core/strings.dart';
import 'package:hifazat/data/models/air_quality_data.dart';
import 'package:hifazat/data/models/geocoding_result.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/data/models/weather_data.dart';
import 'package:hifazat/data/models/drought_data.dart';
import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/data/open_meteo/air_quality_client.dart';
import 'package:hifazat/data/open_meteo/drought_client.dart';
import 'package:hifazat/data/open_meteo/flash_flood_client.dart';
import 'package:hifazat/data/open_meteo/flood_client.dart';
import 'package:hifazat/data/open_meteo/geocoding_client.dart';
import 'package:hifazat/data/open_meteo/weather_client.dart';
import 'package:hifazat/data/hazard_source.dart';
import 'package:hifazat/services/hazard_cache.dart';
import 'package:hifazat/services/tts_service.dart';

// ── Language ─────────────────────────────────────────────────────────────────

const _kIsUrdu = 'is_urdu';

/// true = Urdu (default for Pakistani users), false = English.
final languageProvider =
    StateNotifierProvider<LanguageNotifier, bool>((ref) => LanguageNotifier(true));

class LanguageNotifier extends StateNotifier<bool> {
  LanguageNotifier(super.isUrdu);

  void toggle() {
    state = !state;
    _persist(state);
  }

  Future<void> _persist(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsUrdu, v);
  }
}

final stringsProvider = Provider<AppStrings>(
  (ref) => AppStrings(ref.watch(languageProvider)),
);

// ── Pinned location ───────────────────────────────────────────────────────────

const _kPinnedLocation = 'pinned_location';

final pinnedLocationProvider =
    StateNotifierProvider<PinnedLocationNotifier, PinnedLocation?>(
  (ref) => PinnedLocationNotifier(null),
);

class PinnedLocationNotifier extends StateNotifier<PinnedLocation?> {
  PinnedLocationNotifier(super.initial);

  void set(PinnedLocation loc) {
    state = loc;
    _persist(loc);
  }

  void clear() {
    state = null;
    _clear();
  }

  Future<void> _persist(PinnedLocation loc) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPinnedLocation, loc.toJsonString());
  }

  Future<void> _clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPinnedLocation);
  }
}

// ── Weather ───────────────────────────────────────────────────────────────────

/// Fetches weather + hourly heat data. Falls back to cache when offline.
final weatherProvider = FutureProvider<WeatherData?>((ref) async {
  final location = ref.watch(pinnedLocationProvider);
  if (location == null) return null;
  try {
    final data = await OpenMeteoWeatherClient().fetchWeather(location);
    unawaited(HazardCache.saveWeather(data));
    return data;
  } catch (_) {
    return HazardCache.loadWeather();
  }
});

// ── Air quality ───────────────────────────────────────────────────────────────

/// Fetches AQI + PM2.5 / PM10. Falls back to cache when offline.
final airQualityProvider = FutureProvider<AirQualityData?>((ref) async {
  final location = ref.watch(pinnedLocationProvider);
  if (location == null) return null;
  try {
    final data = await OpenMeteoAirQualityClient().fetchAirQuality(location);
    unawaited(HazardCache.saveAqi(data));
    return data;
  } catch (_) {
    return HazardCache.loadAqi();
  }
});

// ── Flood ─────────────────────────────────────────────────────────────────────

/// Flood Hub seam: change [OpenMeteoFloodClient] to [FloodHubClient] here
/// when you receive Flood Hub API access. No other file needs to change.
final floodSourceProvider = Provider<FloodSource>(
  (ref) => OpenMeteoFloodClient(),
);

final riverineFloodProvider = FutureProvider<RiverineFloodData?>((ref) async {
  final loc = ref.watch(pinnedLocationProvider);
  if (loc == null) return null;
  try {
    final data = await ref.read(floodSourceProvider).fetchFlood(loc);
    unawaited(HazardCache.saveFlood(data));
    return data;
  } catch (_) {
    return HazardCache.loadFlood();
  }
});

final flashFloodProvider = FutureProvider<FlashFloodAssessment?>((ref) async {
  final loc = ref.watch(pinnedLocationProvider);
  if (loc == null) return null;
  return FlashFloodClient().assess(loc);
});

// ── Drought ───────────────────────────────────────────────────────────────────

/// Info-only precipitation deficit card. Falls back to cache when offline.
final droughtProvider = FutureProvider<DroughtData?>((ref) async {
  final loc = ref.watch(pinnedLocationProvider);
  if (loc == null) return null;
  try {
    final data = await DroughtClient().fetchDrought(loc);
    unawaited(HazardCache.saveDrought(data));
    return data;
  } catch (_) {
    return HazardCache.loadDrought();
  }
});

// ── TTS service ───────────────────────────────────────────────────────────────

/// Singleton TTS wrapper. Not autoDispose so the Urdu-check cache persists.
final ttsServiceProvider = Provider<TtsService>((ref) {
  final svc = TtsService();
  ref.onDispose(svc.dispose);
  return svc;
});

// ── Geocoding search ──────────────────────────────────────────────────────────

class GeocodingState {
  final List<GeocodingResult> results;
  final bool isLoading;
  final String? error;

  const GeocodingState({
    this.results = const [],
    this.isLoading = false,
    this.error,
  });
}

final geocodingProvider =
    StateNotifierProvider.autoDispose<GeocodingNotifier, GeocodingState>(
  (ref) => GeocodingNotifier(),
);

class GeocodingNotifier extends StateNotifier<GeocodingState> {
  GeocodingNotifier() : super(const GeocodingState());

  final _client = OpenMeteoGeocodingClient();

  Future<void> search(String query) async {
    if (query.trim().length < 2) {
      state = const GeocodingState();
      return;
    }
    state = const GeocodingState(isLoading: true);
    try {
      final results = await _client.search(query);
      state = GeocodingState(results: results);
    } catch (e) {
      state = GeocodingState(error: e.toString());
    }
  }

  void clear() => state = const GeocodingState();
}
