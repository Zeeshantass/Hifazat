import 'package:flutter_test/flutter_test.dart';
import 'package:hifazat/domain/aqi_thresholds.dart';

void main() {
  group('aqiBandFor — boundary values', () {
    test('AQI 0 → good', () => expect(aqiBandFor(0), AqiBand.good));
    test('AQI 50 → good', () => expect(aqiBandFor(50), AqiBand.good));
    test('AQI 51 → moderate', () => expect(aqiBandFor(51), AqiBand.moderate));
    test('AQI 100 → moderate', () => expect(aqiBandFor(100), AqiBand.moderate));
    test('AQI 101 → sensitiveGroups',
        () => expect(aqiBandFor(101), AqiBand.sensitiveGroups));
    test('AQI 150 → sensitiveGroups',
        () => expect(aqiBandFor(150), AqiBand.sensitiveGroups));
    test('AQI 151 → unhealthy',
        () => expect(aqiBandFor(151), AqiBand.unhealthy));
    test('AQI 200 → unhealthy',
        () => expect(aqiBandFor(200), AqiBand.unhealthy));
    test('AQI 201 → veryUnhealthy',
        () => expect(aqiBandFor(201), AqiBand.veryUnhealthy));
    test('AQI 300 → veryUnhealthy',
        () => expect(aqiBandFor(300), AqiBand.veryUnhealthy));
    test('AQI 301 → hazardous',
        () => expect(aqiBandFor(301), AqiBand.hazardous));
    test('AQI 500 → hazardous',
        () => expect(aqiBandFor(500), AqiBand.hazardous));
  });

  group('shouldPushAqiAlert', () {
    test('150 → no alert', () => expect(shouldPushAqiAlert(150), isFalse));
    test('151 → alert', () => expect(shouldPushAqiAlert(151), isTrue));
    test('300 → alert', () => expect(shouldPushAqiAlert(300), isTrue));
  });

  group('hasEscalated', () {
    test('good → moderate → true',
        () => expect(hasEscalated(30, 75), isTrue));
    test('unhealthy → unhealthy → false',
        () => expect(hasEscalated(160, 190), isFalse));
    test('unhealthy → moderate → false (de-escalation)',
        () => expect(hasEscalated(180, 80), isFalse));
    test('moderate → veryUnhealthy → true',
        () => expect(hasEscalated(80, 250), isTrue));
  });

  group('AqiBandInfo.actionEn — not empty for any band', () {
    for (final band in AqiBand.values) {
      test(band.name, () => expect(band.actionEn, isNotEmpty));
    }
  });

  group('AqiBandInfo.actionUr — not empty for any band', () {
    for (final band in AqiBand.values) {
      test(band.name, () => expect(band.actionUr, isNotEmpty));
    }
  });

  group('AqiBandInfo.shareText — contains AQI value', () {
    test('includes AQI number in output', () {
      final text = AqiBand.unhealthy.shareText(185, 75.3, 'Karachi');
      expect(text, contains('185'));
      expect(text, contains('75.3'));
      expect(text, contains('Karachi'));
      expect(text, contains('pmd.gov.pk'));
    });
  });

  group('AqiBandInfo.ttsUtterance — includes location + AQI', () {
    test('Urdu utterance', () {
      final text = AqiBand.unhealthy.ttsUtterance(185, true, 'کراچی');
      expect(text, contains('185'));
      expect(text, contains('کراچی'));
    });
    test('English utterance', () {
      final text = AqiBand.unhealthy.ttsUtterance(185, false, 'Karachi');
      expect(text, contains('185'));
      expect(text, contains('Karachi'));
    });
  });
}
