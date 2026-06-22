import 'package:flutter_test/flutter_test.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/domain/flood_thresholds.dart';

void main() {
  // ── riverineBandFor — with historical max ─────────────────────────────────
  group('riverineBandFor — with historicalMaxDischarge', () {
    test('<65% of max → normal',
        () => expect(riverineBandFor(peakForecastDischarge: 600, baselineDischarge: 100, historicalMaxDischarge: 1000), FloodBand.normal));
    test('65% of max → watch',
        () => expect(riverineBandFor(peakForecastDischarge: 650, baselineDischarge: 100, historicalMaxDischarge: 1000), FloodBand.watch));
    test('85% of max → warning',
        () => expect(riverineBandFor(peakForecastDischarge: 850, baselineDischarge: 100, historicalMaxDischarge: 1000), FloodBand.warning));
    test('100% of max → danger',
        () => expect(riverineBandFor(peakForecastDischarge: 1000, baselineDischarge: 100, historicalMaxDischarge: 1000), FloodBand.danger));
    test('>100% of max → danger',
        () => expect(riverineBandFor(peakForecastDischarge: 1200, baselineDischarge: 100, historicalMaxDischarge: 1000), FloodBand.danger));
  });

  // ── riverineBandFor — fallback (no historical max) ────────────────────────
  group('riverineBandFor — ratio fallback', () {
    test('ratio 1.0 → normal',
        () => expect(riverineBandFor(peakForecastDischarge: 100, baselineDischarge: 100), FloodBand.normal));
    test('ratio 1.5 → watch',
        () => expect(riverineBandFor(peakForecastDischarge: 150, baselineDischarge: 100), FloodBand.watch));
    test('ratio 2.0 → warning',
        () => expect(riverineBandFor(peakForecastDischarge: 200, baselineDischarge: 100), FloodBand.warning));
    test('ratio 3.0 → danger',
        () => expect(riverineBandFor(peakForecastDischarge: 300, baselineDischarge: 100), FloodBand.danger));
    test('zero baseline → normal (safe default)',
        () => expect(riverineBandFor(peakForecastDischarge: 500, baselineDischarge: 0), FloodBand.normal));
  });

  // ── shouldPushRiverineAlert ───────────────────────────────────────────────
  group('shouldPushRiverineAlert', () {
    test('normal → no push', () => expect(shouldPushRiverineAlert(FloodBand.normal), isFalse));
    test('watch → no push', () => expect(shouldPushRiverineAlert(FloodBand.watch), isFalse));
    test('warning → push', () => expect(shouldPushRiverineAlert(FloodBand.warning), isTrue));
    test('danger → push', () => expect(shouldPushRiverineAlert(FloodBand.danger), isTrue));
  });

  // ── flashFloodRiskFor ─────────────────────────────────────────────────────
  group('flashFloodRiskFor — not in low area → always none', () {
    for (final mm in [0.0, 50.0, 200.0]) {
      test('$mm mm, not in low area → none',
          () => expect(flashFloodRiskFor(maxUpstreamPrecip6h: mm, userIsInLowArea: false), FlashFloodRisk.none));
    }
  });

  group('flashFloodRiskFor — in low area', () {
    test('<25 mm → none',
        () => expect(flashFloodRiskFor(maxUpstreamPrecip6h: 24.9, userIsInLowArea: true), FlashFloodRisk.none));
    test('25 mm → elevated',
        () => expect(flashFloodRiskFor(maxUpstreamPrecip6h: 25, userIsInLowArea: true), FlashFloodRisk.elevated));
    test('49 mm → elevated',
        () => expect(flashFloodRiskFor(maxUpstreamPrecip6h: 49, userIsInLowArea: true), FlashFloodRisk.elevated));
    test('50 mm → high (brief threshold)',
        () => expect(flashFloodRiskFor(maxUpstreamPrecip6h: 50, userIsInLowArea: true), FlashFloodRisk.high));
    test('99 mm → high',
        () => expect(flashFloodRiskFor(maxUpstreamPrecip6h: 99, userIsInLowArea: true), FlashFloodRisk.high));
    test('100 mm → extreme',
        () => expect(flashFloodRiskFor(maxUpstreamPrecip6h: 100, userIsInLowArea: true), FlashFloodRisk.extreme));
  });

  // ── shouldPushFlashFloodAlert ──────────────────────────────────────────────
  group('shouldPushFlashFloodAlert', () {
    test('none → no push', () => expect(shouldPushFlashFloodAlert(FlashFloodRisk.none), isFalse));
    test('elevated → no push', () => expect(shouldPushFlashFloodAlert(FlashFloodRisk.elevated), isFalse));
    test('high → push', () => expect(shouldPushFlashFloodAlert(FlashFloodRisk.high), isTrue));
    test('extreme → push', () => expect(shouldPushFlashFloodAlert(FlashFloodRisk.extreme), isTrue));
  });

  // ── maxRollingPrecip ──────────────────────────────────────────────────────
  group('maxRollingPrecip', () {
    test('6h window on uniform rain',
        () => expect(maxRollingPrecip([10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0], 6), closeTo(60, 0.01)));
    test('peak in middle',
        () => expect(maxRollingPrecip([0, 0, 20, 30, 25, 0, 0, 0, 0, 0, 0, 0], 6), closeTo(75, 0.01)));
    test('window longer than array → sums all',
        () => expect(maxRollingPrecip([10.0, 20.0, 30.0], 12), closeTo(60, 0.01)));
    test('empty list → 0',
        () => expect(maxRollingPrecip([], 6), 0));
  });

  // ── FloodBandInfo text — non-empty for every band ─────────────────────────
  group('FloodBandInfo text', () {
    for (final band in FloodBand.values) {
      test('${band.name} actionEn not empty', () => expect(band.actionEn, isNotEmpty));
      test('${band.name} actionUr not empty', () => expect(band.actionUr, isNotEmpty));
    }
  });

  // ── FlashFloodRiskInfo text ───────────────────────────────────────────────
  group('FlashFloodRiskInfo text', () {
    for (final risk in FlashFloodRisk.values) {
      test('${risk.name} actionEn not empty', () => expect(risk.actionEn, isNotEmpty));
      test('${risk.name} actionUr not empty', () => expect(risk.actionUr, isNotEmpty));
    }
  });

  // ── toHazardAlert ─────────────────────────────────────────────────────────
  group('FloodBandInfo.toHazardAlert', () {
    test('normal → null', () => expect(FloodBand.normal.toHazardAlert(100, 'Sukkur'), isNull));
    test('watch → non-null', () => expect(FloodBand.watch.toHazardAlert(200, 'Sukkur'), isNotNull));
    test('danger alert contains location', () {
      final a = FloodBand.danger.toHazardAlert(500, 'Sukkur')!;
      expect(a.titleEn, contains('Sukkur'));
      expect(a.triggerValue, 500.0);
    });
  });

  group('FlashFloodRiskInfo.toHazardAlert', () {
    test('none → null', () => expect(FlashFloodRisk.none.toHazardAlert(10, 'Peshawar'), isNull));
    test('elevated → null (below push threshold)', () => expect(FlashFloodRisk.elevated.toHazardAlert(30, 'Peshawar'), isNull));
    test('high → non-null', () => expect(FlashFloodRisk.high.toHazardAlert(60, 'Peshawar'), isNotNull));
    test('extreme → non-null', () => expect(FlashFloodRisk.extreme.toHazardAlert(120, 'Peshawar'), isNotNull));
  });

  // ── upstreamPoints ────────────────────────────────────────────────────────
  group('upstreamPoints', () {
    test('returns exactly 5 points', () {
      final loc = _fakeLocation(31.5, 74.3);
      expect(upstreamPoints(loc).length, 5);
    });
    test('all points are north of (or same lat/lon as) the user', () {
      final loc = _fakeLocation(31.5, 74.3);
      for (final p in upstreamPoints(loc)) {
        expect(p.lat, greaterThanOrEqualTo(loc.latitude));
      }
    });
  });
}

PinnedLocation _fakeLocation(double lat, double lon) => PinnedLocation(
      name: 'Test',
      latitude: lat,
      longitude: lon,
    );
