// Pure Dart — no Flutter imports. Every function here is independently unit-testable.

import 'package:hifazat/data/models/hazard_alert.dart';

// ── Band enum ─────────────────────────────────────────────────────────────────

enum AqiBand {
  good,            // 0–50
  moderate,        // 51–100
  sensitiveGroups, // 101–150
  unhealthy,       // 151–200
  veryUnhealthy,   // 201–300
  hazardous,       // 301+
}

// ── Core threshold function (life-safety logic) ───────────────────────────────

/// Maps a US AQI integer to its [AqiBand].
/// This is the core life-safety function — test it exhaustively.
AqiBand aqiBandFor(int aqi) {
  if (aqi <= 50) return AqiBand.good;
  if (aqi <= 100) return AqiBand.moderate;
  if (aqi <= 150) return AqiBand.sensitiveGroups;
  if (aqi <= 200) return AqiBand.unhealthy;
  if (aqi <= 300) return AqiBand.veryUnhealthy;
  return AqiBand.hazardous;
}

/// Returns true when AQI warrants a push notification (per brief: 151+).
bool shouldPushAqiAlert(int aqi) => aqi > 150;

/// Returns true when the new AQI has crossed into a worse alert band
/// compared to the previous value — used to avoid repeat notifications.
bool hasEscalated(int previousAqi, int newAqi) {
  return aqiBandFor(newAqi).index > aqiBandFor(previousAqi).index;
}

// ── Band metadata (text + UI info, no Flutter types) ─────────────────────────

extension AqiBandInfo on AqiBand {
  String get nameEn => switch (this) {
        AqiBand.good => 'Good',
        AqiBand.moderate => 'Moderate',
        AqiBand.sensitiveGroups => 'Unhealthy for Sensitive Groups',
        AqiBand.unhealthy => 'Unhealthy',
        AqiBand.veryUnhealthy => 'Very Unhealthy',
        AqiBand.hazardous => 'Hazardous',
      };

  String get nameUr => switch (this) {
        AqiBand.good => 'اچھا',
        AqiBand.moderate => 'درمیانہ',
        AqiBand.sensitiveGroups => 'حساس افراد کے لیے نقصاندہ',
        AqiBand.unhealthy => 'نقصاندہ',
        AqiBand.veryUnhealthy => 'بہت نقصاندہ',
        AqiBand.hazardous => 'خطرناک',
      };

  /// The single most important action for this band — shown prominently on cards.
  String get actionEn => switch (this) {
        AqiBand.good => 'Outdoor activities are safe.',
        AqiBand.moderate =>
          'Unusually sensitive people should limit prolonged outdoor exertion.',
        AqiBand.sensitiveGroups =>
          'Children, elderly, and people with lung or heart disease should reduce outdoor exertion.',
        AqiBand.unhealthy =>
          'Wear a mask outdoors. Keep children and elderly indoors.',
        AqiBand.veryUnhealthy =>
          'Avoid all outdoor activity. Wear an N95 mask if you must go outside.',
        AqiBand.hazardous =>
          'Stay indoors, seal windows. Stop all outdoor activity immediately.',
      };

  String get actionUr => switch (this) {
        AqiBand.good => 'کھلی ہوا میں سرگرمیاں محفوظ ہیں۔',
        AqiBand.moderate =>
          'غیر معمولی حساس افراد لمبی بیرونی سرگرمیاں محدود کریں۔',
        AqiBand.sensitiveGroups =>
          'بچے، بزرگ، سانس اور دل کے مریض باہر کی سرگرمیاں کم کریں۔',
        AqiBand.unhealthy =>
          'باہر ماسک پہنیں۔ بچوں اور بزرگوں کو گھر میں رکھیں۔',
        AqiBand.veryUnhealthy =>
          'تمام بیرونی سرگرمیوں سے گریز کریں۔ N95 ماسک پہنیں۔',
        AqiBand.hazardous =>
          'گھر میں رہیں، کھڑکیاں بند رکھیں۔ تمام بیرونی سرگرمیاں فوری بند کریں۔',
      };

  List<String> get atRiskEn => switch (this) {
        AqiBand.good => const [],
        AqiBand.moderate => const ['Unusually sensitive people'],
        AqiBand.sensitiveGroups => const [
            'Children',
            'Elderly',
            'People with respiratory disease',
            'People with heart disease',
          ],
        AqiBand.unhealthy => const [
            'Everyone',
            'Especially: children, elderly, outdoor workers',
          ],
        AqiBand.veryUnhealthy => const ['Everyone'],
        AqiBand.hazardous => const ['Everyone — serious health effects possible'],
      };

  List<String> get atRiskUr => switch (this) {
        AqiBand.good => const [],
        AqiBand.moderate => const ['غیر معمولی حساس افراد'],
        AqiBand.sensitiveGroups => const [
            'بچے',
            'بزرگ',
            'سانس کے مریض',
            'دل کے مریض',
          ],
        AqiBand.unhealthy => const [
            'سب',
            'خاص کر: بچے، بزرگ، باہر کام کرنے والے',
          ],
        AqiBand.veryUnhealthy => const ['سب'],
        AqiBand.hazardous => const ['سب — سنگین صحت اثرات ممکن'],
      };

  String name(bool isUrdu) => isUrdu ? nameUr : nameEn;
  String action(bool isUrdu) => isUrdu ? actionUr : actionEn;
  List<String> atRisk(bool isUrdu) => isUrdu ? atRiskUr : atRiskEn;

  /// Text read by the TTS speaker for this band + AQI value.
  String ttsUtterance(int aqi, bool isUrdu, String locationName) =>
      isUrdu
          ? '$locationName میں فضائی معیار۔ AQI $aqi۔ $nameUr۔ $actionUr'
          : 'Air quality for $locationName. AQI $aqi. $nameEn. $actionEn';

  /// Plain text suitable for WhatsApp / SMS share.
  String shareText(int aqi, double pm25, String locationName) => '''
🇵🇰 حفاظت | Hifazat — فضائی معیار | Air Quality
$locationName

AQI: $aqi — $nameUr | $nameEn

⚠️ $actionUr
⚠️ $actionEn

PM2.5: ${pm25.toStringAsFixed(1)} µg/m³

یہ سرکاری انتباہات کا متبادل نہیں۔
Not a substitute for official warnings.
pmd.gov.pk | ndma.gov.pk''';

  /// [AlertSeverity] for Phase 5 notifications. null = no push needed.
  AlertSeverity? get _alertSeverity => switch (this) {
        AqiBand.good || AqiBand.moderate || AqiBand.sensitiveGroups => null,
        AqiBand.unhealthy => AlertSeverity.warning,
        AqiBand.veryUnhealthy => AlertSeverity.danger,
        AqiBand.hazardous => AlertSeverity.extreme,
      };

  /// Produces a [HazardAlert] for Phase 5 background notifications.
  /// Returns null when AQI is below the push threshold (≤ 150).
  HazardAlert? toHazardAlert(int aqi, String locationName) {
    final sev = _alertSeverity;
    if (sev == null) return null;
    return HazardAlert(
      hazard: AlertHazard.airQuality,
      severity: sev,
      titleEn: 'Air Quality Alert: $nameEn — $locationName',
      titleUr: 'فضائی معیار انتباہ: $nameUr — $locationName',
      bodyEn: actionEn,
      bodyUr: actionUr,
      detectedAt: DateTime.now(),
      triggerValue: aqi.toDouble(),
    );
  }
}
