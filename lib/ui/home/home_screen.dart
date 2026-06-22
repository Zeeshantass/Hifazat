import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/domain/aqi_thresholds.dart';
import 'package:hifazat/domain/flood_thresholds.dart';
import 'package:hifazat/domain/heat_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/about/about_screen.dart';
import 'package:hifazat/ui/air_quality/air_quality_card.dart';
import 'package:hifazat/ui/drought/drought_card.dart';
import 'package:hifazat/ui/flood/flood_card.dart';
import 'package:hifazat/ui/heat/heat_card.dart';
import 'package:hifazat/ui/location/location_search_screen.dart';
import 'package:hifazat/ui/prepared/prepared_guide_screen.dart';
import 'package:hifazat/ui/widgets/disclaimer_footer.dart';
import 'package:hifazat/ui/widgets/language_toggle.dart';
import 'package:hifazat/ui/widgets/weather_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final location = ref.watch(pinnedLocationProvider);
    final textDir = s.isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              s.appName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textDirection: textDir,
            ),
            Text(
              s.appTagline,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
              textDirection: textDir,
            ),
          ],
        ),
        actions: [
          const LanguageToggle(),
          PopupMenuButton<_MenuChoice>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (choice) {
              switch (choice) {
                case _MenuChoice.guide:
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PreparedGuideScreen()),
                  );
                case _MenuChoice.about:
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _MenuChoice.guide,
                child: Row(children: [
                  const Icon(Icons.shield_outlined, color: HifazatTheme.primary),
                  const SizedBox(width: 8),
                  Text(s.guide),
                ]),
              ),
              PopupMenuItem(
                value: _MenuChoice.about,
                child: Row(children: [
                  const Icon(Icons.info_outline, color: HifazatTheme.primary),
                  const SizedBox(width: 8),
                  Text(s.about),
                ]),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          _LocationBanner(textDir: textDir),
          Expanded(
            child: location == null
                ? _NoLocationBody(textDir: textDir)
                : _HazardList(textDir: textDir),
          ),
        ],
      ),
    );
  }
}

enum _MenuChoice { guide, about }

// ── Location banner ───────────────────────────────────────────────────────────

class _LocationBanner extends ConsumerWidget {
  final TextDirection textDir;
  const _LocationBanner({required this.textDir});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final location = ref.watch(pinnedLocationProvider);

    return Material(
      color: const Color(0xFF0D47A1),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LocationSearchScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            textDirection: textDir,
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  location?.displayName ?? s.tapToSetLocation,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  textDirection: textDir,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.edit_location_alt_outlined,
                  color: Colors.white60, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

// ── No location state ─────────────────────────────────────────────────────────

class _NoLocationBody extends ConsumerWidget {
  final TextDirection textDir;
  const _NoLocationBody({required this.textDir});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);

    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_searching,
                  size: 80, color: HifazatTheme.primary),
              const SizedBox(height: 20),
              Text(
                s.tapToSetLocation,
                style:
                    const TextStyle(fontSize: 17, color: HifazatTheme.primary),
                textAlign: TextAlign.center,
                textDirection: textDir,
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const LocationSearchScreen()),
                ),
                icon: const Icon(Icons.add_location_alt),
                label: Text(s.setLocation, textDirection: textDir),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PreparedGuideScreen()),
                ),
                icon: const Icon(Icons.shield_outlined),
                label: Text(s.guide, textDirection: textDir),
              ),
              const SizedBox(height: 40),
              const DisclaimerFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Hazard list — worst-first ─────────────────────────────────────────────────

class _HazardList extends ConsumerWidget {
  final TextDirection textDir;
  const _HazardList({required this.textDir});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch providers to compute severity scores for ordering
    final aqiAsync = ref.watch(airQualityProvider);
    final weatherAsync = ref.watch(weatherProvider);
    final riverineAsync = ref.watch(riverineFloodProvider);
    final flashAsync = ref.watch(flashFloodProvider);

    final aqi = aqiAsync.valueOrNull?.currentAqi ?? 0;
    final heat =
        weatherAsync.valueOrNull?.apparentTemperatureCelsius ?? 0.0;
    final riverineBand =
        riverineAsync.valueOrNull?.hasRiverReachData == true
            ? riverineBandFromData(riverineAsync.valueOrNull!)
            : FloodBand.normal;
    final flashRisk = flashAsync.valueOrNull != null
        ? flashRiskFromAssessment(flashAsync.valueOrNull!)
        : FlashFloodRisk.none;

    // Severity scores (higher = worse = shown earlier)
    final hazards = [
      (score: aqiBandFor(aqi).index * 2, widget: const AirQualityCard()),
      (score: heatBandFor(heat).index * 2, widget: const HeatCard()),
      (
        score: max(riverineBand.index * 2, flashRisk.index * 2),
        widget: const FloodCard()
      ),
    ];
    final sorted = [...hazards]..sort((a, b) => b.score.compareTo(a.score));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(weatherProvider);
        ref.invalidate(airQualityProvider);
        ref.invalidate(riverineFloodProvider);
        ref.invalidate(flashFloodProvider);
        ref.invalidate(droughtProvider);
      },
      child: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          // Weather context is always first
          const WeatherCard(),
          // Sorted hazard cards (worst first)
          ...sorted.map((h) => h.widget),
          // Drought is always last — info only
          const DroughtCard(),
          const SizedBox(height: 8),
          const DisclaimerFooter(),
        ],
      ),
    );
  }
}
