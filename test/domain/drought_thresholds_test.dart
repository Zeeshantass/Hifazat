import 'package:flutter_test/flutter_test.dart';
import 'package:hifazat/data/models/drought_data.dart';
import 'package:hifazat/domain/drought_thresholds.dart';

void main() {
  group('droughtLevelFor', () {
    test('>125% of baseline → surplus',
        () => expect(droughtLevelFor(recentMm: 130, baselineMm: 100), DroughtLevel.surplus));
    test('100% of baseline → normal',
        () => expect(droughtLevelFor(recentMm: 100, baselineMm: 100), DroughtLevel.normal));
    test('75% of baseline → normal (lower bound)',
        () => expect(droughtLevelFor(recentMm: 75, baselineMm: 100), DroughtLevel.normal));
    test('74% of baseline → mild deficit',
        () => expect(droughtLevelFor(recentMm: 74, baselineMm: 100), DroughtLevel.mild));
    test('50% of baseline → mild (lower bound)',
        () => expect(droughtLevelFor(recentMm: 50, baselineMm: 100), DroughtLevel.mild));
    test('49% of baseline → moderate',
        () => expect(droughtLevelFor(recentMm: 49, baselineMm: 100), DroughtLevel.moderate));
    test('25% of baseline → moderate (lower bound)',
        () => expect(droughtLevelFor(recentMm: 25, baselineMm: 100), DroughtLevel.moderate));
    test('24% of baseline → severe',
        () => expect(droughtLevelFor(recentMm: 24, baselineMm: 100), DroughtLevel.severe));
    test('0 mm → severe',
        () => expect(droughtLevelFor(recentMm: 0, baselineMm: 100), DroughtLevel.severe));
    test('zero baseline → normal (guard)',
        () => expect(droughtLevelFor(recentMm: 0, baselineMm: 0), DroughtLevel.normal));
  });

  group('seasonalBaseline30d', () {
    test('July baseline is highest (monsoon)',
        () {
      final jul = seasonalBaseline30d(DateTime(2024, 7, 15));
      final jan = seasonalBaseline30d(DateTime(2024, 1, 15));
      expect(jul, greaterThan(jan));
    });
    test('August baseline >= July (monsoon peak)',
        () {
      final aug = seasonalBaseline30d(DateTime(2024, 8, 15));
      final jul = seasonalBaseline30d(DateTime(2024, 7, 15));
      expect(aug, greaterThanOrEqualTo(jul));
    });
    test('returns positive value for every month', () {
      for (int m = 1; m <= 12; m++) {
        expect(seasonalBaseline30d(DateTime(2024, m, 1)), greaterThan(0));
      }
    });
  });

  group('DroughtLevelInfo text', () {
    for (final level in DroughtLevel.values) {
      test('${level.name} nameEn not empty', () => expect(level.nameEn, isNotEmpty));
      test('${level.name} nameUr not empty', () => expect(level.nameUr, isNotEmpty));
      test('${level.name} bodyEn not empty', () => expect(level.bodyEn, isNotEmpty));
      test('${level.name} bodyUr not empty', () => expect(level.bodyUr, isNotEmpty));
    }
  });
}
