// Pure Dart — no Flutter imports. Every function here is independently unit-testable.

import 'package:hifazat/data/models/hazard_alert.dart';

// ── Band enum ─────────────────────────────────────────────────────────────────

enum HeatBand {
  none,           // < 32 °C
  caution,        // 32–40 °C
  extremeCaution, // 40–46 °C  ← first push alert (brief: "Push at 40+")
  danger,         // 46–54 °C  ← second push alert
  extremeDanger,  // 54+ °C    ← third push alert
}

// ── Core threshold function (life-safety logic) ───────────────────────────────

/// Maps apparent temperature (heat index, °C) to its [HeatBand].
HeatBand heatBandFor(double apparentTempC) {
  if (apparentTempC < 32) return HeatBand.none;
  if (apparentTempC < 40) return HeatBand.caution;
  if (apparentTempC < 46) return HeatBand.extremeCaution;
  if (apparentTempC < 54) return HeatBand.danger;
  return HeatBand.extremeDanger;
}

/// Returns true when the temperature warrants a push notification (≥ 40 °C).
bool shouldPushHeatAlert(double apparentTempC) => apparentTempC >= 40;

/// Returns true when heat has crossed into a worse push-alert band —
/// used by Phase 5 to avoid repeat notifications at the same band.
bool hasHeatEscalated(double prevTempC, double newTempC) {
  return heatBandFor(newTempC).index > heatBandFor(prevTempC).index &&
      shouldPushHeatAlert(newTempC);
}

// ── Band metadata ─────────────────────────────────────────────────────────────

extension HeatBandInfo on HeatBand {
  String get nameEn => switch (this) {
        HeatBand.none => 'Safe',
        HeatBand.caution => 'Caution',
        HeatBand.extremeCaution => 'Extreme Caution',
        HeatBand.danger => 'Danger',
        HeatBand.extremeDanger => 'Extreme Danger',
      };

  String get nameUr => switch (this) {
        HeatBand.none => 'محفوظ',
        HeatBand.caution => 'احتیاط',
        HeatBand.extremeCaution => 'انتہائی احتیاط',
        HeatBand.danger => 'خطرہ',
        HeatBand.extremeDanger => 'انتہائی خطرہ',
      };

  String get actionEn => switch (this) {
        HeatBand.none =>
          'Heat index is comfortable. No special precautions needed.',
        HeatBand.caution =>
          'Stay hydrated. Limit time in direct sun. Take breaks in shade.',
        HeatBand.extremeCaution =>
          'Avoid outdoor activity between 11 am and 5 pm. Drink water regularly. Check on outdoor workers.',
        HeatBand.danger =>
          'Avoid all outdoor activity. Never leave children or pets in parked cars. Check on elderly and outdoor workers urgently.',
        HeatBand.extremeDanger =>
          'Life-threatening heat. Stay indoors with cooling. Get outdoor workers into shade and water immediately — call emergency services if heatstroke is suspected.',
      };

  String get actionUr => switch (this) {
        HeatBand.none => 'گرمی کا احساس محفوظ ہے۔ کوئی خاص احتیاط ضروری نہیں۔',
        HeatBand.caution =>
          'پانی پیتے رہیں۔ دھوپ میں کم وقت گزاریں۔ سایہ میں آرام کریں۔',
        HeatBand.extremeCaution =>
          'صبح 11 بجے سے شام 5 بجے تک باہر نہ جائیں۔ باقاعدگی سے پانی پیں۔ باہر کام کرنے والوں کا خیال رکھیں۔',
        HeatBand.danger =>
          'تمام بیرونی سرگرمیاں ترک کریں۔ گاڑی میں بچوں یا جانوروں کو نہ چھوڑیں۔ بزرگوں اور مزدوروں کی فوری دیکھ بھال کریں۔',
        HeatBand.extremeDanger =>
          'جان لیوا گرمی۔ ٹھنڈی جگہ میں رہیں۔ باہر کام کرنے والوں کو سایہ اور پانی دیں — لو لگنے کی صورت میں فوری مدد طلب کریں۔',
      };

  List<String> get atRiskEn => switch (this) {
        HeatBand.none => const [],
        HeatBand.caution => const [
            'Elderly',
            'People with chronic heart or lung conditions',
          ],
        HeatBand.extremeCaution => const [
            'Outdoor workers & labourers',
            'Elderly',
            'Children',
            'People with heart or lung disease',
          ],
        HeatBand.danger => const [
            'Everyone',
            'Especially: outdoor workers, elderly, children, pregnant women',
          ],
        HeatBand.extremeDanger => const ['Everyone'],
      };

  List<String> get atRiskUr => switch (this) {
        HeatBand.none => const [],
        HeatBand.caution => const [
            'بزرگ',
            'دل اور پھیپھڑوں کے مریض',
          ],
        HeatBand.extremeCaution => const [
            'باہر کام کرنے والے مزدور',
            'بزرگ',
            'بچے',
            'دل اور پھیپھڑوں کے مریض',
          ],
        HeatBand.danger => const [
            'سب',
            'خاص کر: مزدور، بزرگ، بچے، حاملہ خواتین',
          ],
        HeatBand.extremeDanger => const ['سب'],
      };

  String name(bool isUrdu) => isUrdu ? nameUr : nameEn;
  String action(bool isUrdu) => isUrdu ? actionUr : actionEn;
  List<String> atRisk(bool isUrdu) => isUrdu ? atRiskUr : atRiskEn;

  String ttsUtterance(double tempC, bool isUrdu, String locationName) =>
      isUrdu
          ? '$locationName میں گرمی۔ گرمی کا احساس ${tempC.round()} ڈگری۔ $nameUr۔ $actionUr'
          : 'Heat alert for $locationName. Heat index ${tempC.round()} degrees Celsius. $nameEn. $actionEn';

  String shareText(double tempC, String locationName) => '''
🇵🇰 حفاظت | Hifazat — گرمی | Heat
$locationName

گرمی کا احساس: ${tempC.toStringAsFixed(1)}°C — $nameUr | $nameEn

⚠️ $actionUr
⚠️ $actionEn

یہ سرکاری انتباہات کا متبادل نہیں۔
Not a substitute for official warnings.
pmd.gov.pk | ndma.gov.pk''';

  /// Produces a [HazardAlert] for Phase 5 background notifications.
  /// Returns null when below the push threshold (< 40 °C).
  AlertSeverity? get _alertSeverity => switch (this) {
        HeatBand.none || HeatBand.caution => null,
        HeatBand.extremeCaution => AlertSeverity.warning,
        HeatBand.danger => AlertSeverity.danger,
        HeatBand.extremeDanger => AlertSeverity.extreme,
      };

  HazardAlert? toHazardAlert(double tempC, String locationName) {
    final sev = _alertSeverity;
    if (sev == null) return null;
    return HazardAlert(
      hazard: AlertHazard.heat,
      severity: sev,
      titleEn: 'Heat Alert: $nameEn — $locationName',
      titleUr: 'گرمی انتباہ: $nameUr — $locationName',
      bodyEn: actionEn,
      bodyUr: actionUr,
      detectedAt: DateTime.now(),
      triggerValue: tempC,
    );
  }
}
