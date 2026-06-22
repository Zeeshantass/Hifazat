// Top-level callback for WorkManager — runs in a separate Dart isolate.
// Must be a bare function annotated with @pragma('vm:entry-point') so the
// Dart tree-shaker keeps it in release builds.
// No Riverpod — all state comes from SharedPreferences.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/data/open_meteo/air_quality_client.dart';
import 'package:hifazat/data/open_meteo/flash_flood_client.dart';
import 'package:hifazat/data/open_meteo/flood_client.dart';
import 'package:hifazat/data/open_meteo/weather_client.dart';
import 'package:hifazat/domain/aqi_thresholds.dart';
import 'package:hifazat/domain/flood_thresholds.dart';
import 'package:hifazat/domain/heat_thresholds.dart';
import 'package:hifazat/services/hazard_cache.dart';
import 'package:hifazat/services/notification_service.dart';

const _taskName = 'pollHazards';
const _kLastAqi = 'poll_last_aqi';
const _kLastHeatTemp = 'poll_last_heat_temp';
const _kLastRiverDischarge = 'poll_last_river';
const _kLastFlashRisk = 'poll_last_flash';

/// Register (or replace) the 30-minute periodic background task.
/// Call once from [main] after app startup.
Future<void> registerBackgroundPoll() async {
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    _taskName,
    _taskName,
    frequency: const Duration(minutes: 30),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
    constraints: Constraints(networkType: NetworkType.connected),
    backoffPolicy: BackoffPolicy.linear,
    backoffPolicyDelay: const Duration(minutes: 5),
  );
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await _pollAllHazards();
    } catch (_) {
      // Never throw from the callback — WorkManager reschedules on crash.
    }
    return true;
  });
}

Future<void> _pollAllHazards() async {
  final prefs = await SharedPreferences.getInstance();
  final locJson = prefs.getString('pinned_location');
  if (locJson == null) return;

  PinnedLocation location;
  try {
    location = PinnedLocation.fromJsonString(locJson);
  } catch (_) {
    return;
  }

  await NotificationService.initialize();

  // Run all polls concurrently; individual errors do not abort others.
  await Future.wait([
    _pollAqi(prefs, location),
    _pollHeat(prefs, location),
    _pollRiverine(prefs, location),
    _pollFlash(prefs, location),
  ], eagerError: false);
}

// ── Individual poll functions ─────────────────────────────────────────────────

Future<void> _pollAqi(SharedPreferences prefs, PinnedLocation loc) async {
  try {
    final data = await OpenMeteoAirQualityClient().fetchAirQuality(loc);
    unawaited(HazardCache.saveAqi(data));

    final band = aqiBandFor(data.currentAqi);
    final lastAqi = prefs.getInt(_kLastAqi) ?? 0;

    if (hasEscalated(lastAqi, data.currentAqi)) {
      final alert = band.toHazardAlert(data.currentAqi, loc.displayName);
      if (alert != null) await NotificationService.showAlert(alert);
    }
    await prefs.setInt(_kLastAqi, data.currentAqi);
  } catch (_) {}
}

Future<void> _pollHeat(SharedPreferences prefs, PinnedLocation loc) async {
  try {
    final data = await OpenMeteoWeatherClient().fetchWeather(loc);
    unawaited(HazardCache.saveWeather(data));

    final temp = data.apparentTemperatureCelsius;
    final band = heatBandFor(temp);
    final lastTemp = prefs.getDouble(_kLastHeatTemp) ?? 0.0;

    if (hasHeatEscalated(lastTemp, temp)) {
      final alert = band.toHazardAlert(temp, loc.displayName);
      if (alert != null) await NotificationService.showAlert(alert);
    }
    await prefs.setDouble(_kLastHeatTemp, temp);
  } catch (_) {}
}

Future<void> _pollRiverine(SharedPreferences prefs, PinnedLocation loc) async {
  try {
    final data = await OpenMeteoFloodClient().fetchFlood(loc);
    unawaited(HazardCache.saveFlood(data));

    if (!data.hasRiverReachData) return;

    final band = riverineBandFromData(data);
    final lastDischarge = prefs.getDouble(_kLastRiverDischarge) ?? 0.0;

    // Alert if band escalated OR discharge jumped >50% vs last poll
    if (shouldPushRiverineAlert(band) &&
        data.peakForecastDischarge > lastDischarge * 1.3) {
      final alert = band.toHazardAlert(data.peakForecastDischarge, loc.displayName);
      if (alert != null) await NotificationService.showAlert(alert);
    }
    await prefs.setDouble(_kLastRiverDischarge, data.peakForecastDischarge);
  } catch (_) {}
}

Future<void> _pollFlash(SharedPreferences prefs, PinnedLocation loc) async {
  try {
    final data = await FlashFloodClient().assess(loc);
    final risk = flashRiskFromAssessment(data);
    final lastRiskIndex = prefs.getInt(_kLastFlashRisk) ?? 0;

    if (risk.index > lastRiskIndex && shouldPushFlashFloodAlert(risk)) {
      final alert = risk.toHazardAlert(data.maxUpstreamPrecip6h, loc.displayName);
      if (alert != null) await NotificationService.showAlert(alert);
    }
    await prefs.setInt(_kLastFlashRisk, risk.index);
  } catch (_) {}
}
