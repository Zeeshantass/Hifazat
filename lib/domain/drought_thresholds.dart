// Pure Dart — no Flutter imports. Independently unit-testable.

import 'package:hifazat/data/models/drought_data.dart';

// ── Seasonal baseline ─────────────────────────────────────────────────────────

/// Pakistan national average monthly precipitation (mm).
/// Source: rough climatological estimates; varies hugely by region.
/// Used only for rough info-card comparison — NOT for alerts.
const _monthlyNorm = [
  25.0, // Jan
  25.0, // Feb
  35.0, // Mar
  25.0, // Apr
  15.0, // May
  12.0, // Jun
  85.0, // Jul — monsoon onset
  90.0, // Aug — monsoon peak
  40.0, // Sep — monsoon retreat
  12.0, // Oct
  8.0,  // Nov
  22.0, // Dec
];

/// Returns the 30-day precipitation baseline for the current date.
double seasonalBaseline30d(DateTime date) => _monthlyNorm[date.month - 1];

// ── Threshold function ────────────────────────────────────────────────────────

/// Maps recent 30-day precipitation vs seasonal baseline to a [DroughtLevel].
/// Drought card is info-only; there are no push alerts for drought.
DroughtLevel droughtLevelFor({
  required double recentMm,
  required double baselineMm,
}) {
  if (baselineMm <= 1) return DroughtLevel.normal;
  final pct = recentMm / baselineMm;
  if (pct > 1.25) return DroughtLevel.surplus;
  if (pct >= 0.75) return DroughtLevel.normal;
  if (pct >= 0.50) return DroughtLevel.mild;
  if (pct >= 0.25) return DroughtLevel.moderate;
  return DroughtLevel.severe;
}

// ── Level metadata ────────────────────────────────────────────────────────────

extension DroughtLevelInfo on DroughtLevel {
  String get nameEn => switch (this) {
        DroughtLevel.surplus => 'Surplus',
        DroughtLevel.normal => 'Normal',
        DroughtLevel.mild => 'Mild Deficit',
        DroughtLevel.moderate => 'Moderate Deficit',
        DroughtLevel.severe => 'Severe Deficit',
      };

  String get nameUr => switch (this) {
        DroughtLevel.surplus => 'زیادہ بارش',
        DroughtLevel.normal => 'معمول',
        DroughtLevel.mild => 'ہلکی کمی',
        DroughtLevel.moderate => 'درمیانی کمی',
        DroughtLevel.severe => 'شدید کمی',
      };

  String get bodyEn => switch (this) {
        DroughtLevel.surplus => 'Above-average rainfall in the past 30 days.',
        DroughtLevel.normal => 'Rainfall near seasonal average. No deficit detected.',
        DroughtLevel.mild =>
          'Slightly below-average rainfall. Monitor water usage.',
        DroughtLevel.moderate =>
          'Significant rainfall deficit. Conserve water. Crops may be affected.',
        DroughtLevel.severe =>
          'Severe rainfall deficit. Critical water scarcity risk. Follow district advisories.',
      };

  String get bodyUr => switch (this) {
        DroughtLevel.surplus => 'پچھلے 30 دنوں میں معمول سے زیادہ بارش۔',
        DroughtLevel.normal => 'بارش معمول کے قریب۔ کوئی کمی نہیں۔',
        DroughtLevel.mild =>
          'بارش قدرے کم۔ پانی کا محتاط استعمال کریں۔',
        DroughtLevel.moderate =>
          'بارش میں نمایاں کمی۔ پانی بچائیں۔ فصلیں متاثر ہو سکتی ہیں۔',
        DroughtLevel.severe =>
          'بارش میں شدید کمی۔ پانی کی سنگین قلت کا خطرہ۔ ضلعی ہدایات پر عمل کریں۔',
      };

  String name(bool isUrdu) => isUrdu ? nameUr : nameEn;
  String body(bool isUrdu) => isUrdu ? bodyUr : bodyEn;
}
