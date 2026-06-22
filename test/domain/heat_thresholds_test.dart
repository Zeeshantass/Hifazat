import 'package:flutter_test/flutter_test.dart';
import 'package:hifazat/domain/heat_thresholds.dart';

void main() {
  group('heatBandFor — boundary values', () {
    test('31.9 °C → none', () => expect(heatBandFor(31.9), HeatBand.none));
    test('32.0 °C → caution', () => expect(heatBandFor(32.0), HeatBand.caution));
    test('39.9 °C → caution', () => expect(heatBandFor(39.9), HeatBand.caution));
    test('40.0 °C → extremeCaution',
        () => expect(heatBandFor(40.0), HeatBand.extremeCaution));
    test('45.9 °C → extremeCaution',
        () => expect(heatBandFor(45.9), HeatBand.extremeCaution));
    test('46.0 °C → danger', () => expect(heatBandFor(46.0), HeatBand.danger));
    test('53.9 °C → danger', () => expect(heatBandFor(53.9), HeatBand.danger));
    test('54.0 °C → extremeDanger',
        () => expect(heatBandFor(54.0), HeatBand.extremeDanger));
    test('70.0 °C → extremeDanger',
        () => expect(heatBandFor(70.0), HeatBand.extremeDanger));
  });

  group('shouldPushHeatAlert', () {
    test('39.9 °C → no push', () => expect(shouldPushHeatAlert(39.9), isFalse));
    test('40.0 °C → push', () => expect(shouldPushHeatAlert(40.0), isTrue));
    test('46.0 °C → push', () => expect(shouldPushHeatAlert(46.0), isTrue));
    test('54.0 °C → push', () => expect(shouldPushHeatAlert(54.0), isTrue));
  });

  group('hasHeatEscalated', () {
    test('caution → extremeCaution → true',
        () => expect(hasHeatEscalated(35, 41), isTrue));
    test('extremeCaution → extremeCaution → false (same band)',
        () => expect(hasHeatEscalated(41, 43), isFalse));
    test('danger → extremeDanger → true',
        () => expect(hasHeatEscalated(50, 55), isTrue));
    test('extremeDanger → danger → false (de-escalation)',
        () => expect(hasHeatEscalated(56, 48), isFalse));
    test('none → caution → false (below push threshold)',
        () => expect(hasHeatEscalated(28, 36), isFalse));
    test('none → extremeCaution → true (crosses push threshold)',
        () => expect(hasHeatEscalated(28, 42), isTrue));
  });

  group('HeatBandInfo text — non-empty for all bands', () {
    for (final band in HeatBand.values) {
      test('${band.name} actionEn not empty',
          () => expect(band.actionEn, isNotEmpty));
      test('${band.name} actionUr not empty',
          () => expect(band.actionUr, isNotEmpty));
      test('${band.name} nameEn not empty',
          () => expect(band.nameEn, isNotEmpty));
      test('${band.name} nameUr not empty',
          () => expect(band.nameUr, isNotEmpty));
    }
  });

  group('HeatBandInfo.toHazardAlert', () {
    test('none → no alert',
        () => expect(HeatBand.none.toHazardAlert(25, 'Karachi'), isNull));
    test('caution → no alert',
        () => expect(HeatBand.caution.toHazardAlert(36, 'Karachi'), isNull));
    test('extremeCaution → alert',
        () => expect(HeatBand.extremeCaution.toHazardAlert(42, 'Karachi'), isNotNull));
    test('danger → alert',
        () => expect(HeatBand.danger.toHazardAlert(50, 'Karachi'), isNotNull));
    test('extremeDanger → alert',
        () => expect(HeatBand.extremeDanger.toHazardAlert(56, 'Karachi'), isNotNull));
    test('alert contains location', () {
      final alert = HeatBand.danger.toHazardAlert(50, 'لاہور')!;
      expect(alert.titleUr, contains('لاہور'));
      expect(alert.triggerValue, 50.0);
    });
  });

  group('HeatBandInfo.shareText', () {
    test('contains temperature and location', () {
      final text = HeatBand.danger.shareText(50.5, 'Karachi');
      expect(text, contains('50.5'));
      expect(text, contains('Karachi'));
      expect(text, contains('pmd.gov.pk'));
    });
  });

  group('HeatBandInfo.ttsUtterance', () {
    test('Urdu utterance contains location and temp', () {
      final text = HeatBand.danger.ttsUtterance(50.0, true, 'کراچی');
      expect(text, contains('50'));
      expect(text, contains('کراچی'));
    });
    test('English utterance contains location and temp', () {
      final text = HeatBand.danger.ttsUtterance(50.0, false, 'Karachi');
      expect(text, contains('50'));
      expect(text, contains('Karachi'));
    });
  });
}
