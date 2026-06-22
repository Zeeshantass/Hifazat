// Pure Dart — no Flutter imports. Every function here is independently unit-testable.

import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/data/models/hazard_alert.dart';
import 'package:hifazat/data/models/pinned_location.dart';

// ── Riverine ──────────────────────────────────────────────────────────────────

enum FloodBand {
  normal, // No elevated risk
  watch,  // Discharge rising; worth monitoring
  warning, // Significant rise approaching danger levels
  danger,  // Approaching or exceeding historical threshold
}

/// Determines the riverine [FloodBand] from forecast discharge.
///
/// Prefers comparison against [historicalMaxDischarge] when available.
/// Falls back to comparing [peakForecastDischarge] against [baselineDischarge]
/// (e.g. today's or a seasonal mean) when historical data is absent.
FloodBand riverineBandFor({
  required double peakForecastDischarge,
  required double baselineDischarge,
  double? historicalMaxDischarge,
}) {
  if (historicalMaxDischarge != null && historicalMaxDischarge > 0) {
    final pct = peakForecastDischarge / historicalMaxDischarge;
    if (pct >= 1.00) return FloodBand.danger;
    if (pct >= 0.85) return FloodBand.warning;
    if (pct >= 0.65) return FloodBand.watch;
    return FloodBand.normal;
  }

  // Fallback: ratio to baseline (today's discharge or mean of recent days)
  if (baselineDischarge <= 0) return FloodBand.normal;
  final ratio = peakForecastDischarge / baselineDischarge;
  if (ratio >= 3.0) return FloodBand.danger;
  if (ratio >= 2.0) return FloodBand.warning;
  if (ratio >= 1.5) return FloodBand.watch;
  return FloodBand.normal;
}

/// Returns true if the discharge warrants a push notification.
bool shouldPushRiverineAlert(FloodBand band) =>
    band == FloodBand.warning || band == FloodBand.danger;

/// Convenience: compute band directly from a [RiverineFloodData] object.
FloodBand riverineBandFromData(RiverineFloodData data) {
  final baseline = data.historical.isNotEmpty
      ? data.historical.map((p) => p.dischargeCubicMPS).reduce((a, b) => a + b) /
          data.historical.length
      : (data.forecast.isNotEmpty ? data.forecast.first.dischargeCubicMPS : 0.0);

  return riverineBandFor(
    peakForecastDischarge: data.peakForecastDischarge,
    baselineDischarge: baseline,
    historicalMaxDischarge: data.historicalMaxDischarge,
  );
}

// ── Flash flood ───────────────────────────────────────────────────────────────

enum FlashFloodRisk {
  none,     // No upstream heavy rain or user is not in a low area
  elevated, // 25–50 mm/6 h upstream + user in low area
  high,     // 50–100 mm/6 h upstream + user in low area  ← brief threshold
  extreme,  // >100 mm/6 h upstream + user in low area
}

/// Maps upstream 6-hour precipitation and terrain context to a [FlashFloodRisk].
///
/// [maxUpstreamPrecip6h]: highest 6-h rolling sum across all upstream points (mm).
/// [userIsInLowArea]: true when at least one upstream point has elevation
///   > user elevation + 20 m (i.e. the user may be in a valley or watercourse).
FlashFloodRisk flashFloodRiskFor({
  required double maxUpstreamPrecip6h,
  required bool userIsInLowArea,
}) {
  if (!userIsInLowArea) return FlashFloodRisk.none;
  if (maxUpstreamPrecip6h < 25) return FlashFloodRisk.none;
  if (maxUpstreamPrecip6h < 50) return FlashFloodRisk.elevated;
  if (maxUpstreamPrecip6h < 100) return FlashFloodRisk.high;
  return FlashFloodRisk.extreme;
}

/// Returns true when a flash-flood warning should be pushed (≥ 50 mm/6 h upstream).
bool shouldPushFlashFloodAlert(FlashFloodRisk risk) =>
    risk == FlashFloodRisk.high || risk == FlashFloodRisk.extreme;

/// Convenience: compute risk from a [FlashFloodAssessment] object.
FlashFloodRisk flashRiskFromAssessment(FlashFloodAssessment a) =>
    flashFloodRiskFor(
      maxUpstreamPrecip6h: a.maxUpstreamPrecip6h,
      userIsInLowArea: a.userIsInLowArea,
    );

// ── Band metadata ─────────────────────────────────────────────────────────────

extension FloodBandInfo on FloodBand {
  String get nameEn => switch (this) {
        FloodBand.normal => 'Normal',
        FloodBand.watch => 'Watch',
        FloodBand.warning => 'Warning',
        FloodBand.danger => 'Danger',
      };

  String get nameUr => switch (this) {
        FloodBand.normal => 'معمول',
        FloodBand.watch => 'نگرانی',
        FloodBand.warning => 'انتباہ',
        FloodBand.danger => 'خطرہ',
      };

  String get actionEn => switch (this) {
        FloodBand.normal => 'River discharge is within normal range. No immediate flood risk from river.',
        FloodBand.watch =>
          'River discharge is rising. Monitor updates and stay aware of official warnings.',
        FloodBand.warning =>
          'Significant rise in river discharge forecast. Avoid riverbanks and low-lying areas. Prepare your family emergency kit.',
        FloodBand.danger =>
          'River discharge is approaching or exceeding historical highs. Move away from riverbanks and flood plains immediately. Follow NDMA / PDMA instructions.',
      };

  String get actionUr => switch (this) {
        FloodBand.normal => 'دریا کا بہاؤ معمول کی حدود میں ہے۔ فوری سیلاب کا کوئی خطرہ نہیں۔',
        FloodBand.watch =>
          'دریا کا بہاؤ بڑھ رہا ہے۔ سرکاری اعلانات پر نظر رکھیں۔',
        FloodBand.warning =>
          'دریا کے بہاؤ میں نمایاں اضافہ متوقع ہے۔ کنارے اور نچلے علاقے چھوڑ دیں۔ ہنگامی سامان تیار رکھیں۔',
        FloodBand.danger =>
          'دریا کا بہاؤ تاریخی حدوں سے تجاوز کر رہا ہے۔ فوری طور پر دریا کے قریب سے ہٹ جائیں۔ NDMA / PDMA ہدایات پر عمل کریں۔',
      };

  List<String> get atRiskEn => switch (this) {
        FloodBand.normal => const [],
        FloodBand.watch => const ['People living near rivers or low-lying areas'],
        FloodBand.warning => const [
            'Residents near rivers and floodplains',
            'Farmers with crops near waterways',
            'Livestock near water',
          ],
        FloodBand.danger => const [
            'Everyone near rivers, streams, and low-lying areas',
            'Villages and settlements on floodplains',
          ],
      };

  List<String> get atRiskUr => switch (this) {
        FloodBand.normal => const [],
        FloodBand.watch => const ['دریا یا نچلے علاقوں کے قریب رہنے والے'],
        FloodBand.warning => const [
            'دریاؤں اور سیلابی میدانوں کے قریب بسنے والے',
            'نالوں کے قریب فصلیں اگانے والے کسان',
            'پانی کے قریب مویشی',
          ],
        FloodBand.danger => const [
            'دریاؤں، نالوں اور نچلی زمینوں کے قریب سب',
            'سیلابی میدانوں میں آبادیاں',
          ],
      };

  String name(bool isUrdu) => isUrdu ? nameUr : nameEn;
  String action(bool isUrdu) => isUrdu ? actionUr : actionEn;
  List<String> atRisk(bool isUrdu) => isUrdu ? atRiskUr : atRiskEn;

  AlertSeverity? get _alertSeverity => switch (this) {
        FloodBand.normal => null,
        FloodBand.watch => AlertSeverity.caution,
        FloodBand.warning => AlertSeverity.warning,
        FloodBand.danger => AlertSeverity.danger,
      };

  HazardAlert? toHazardAlert(double dischargeCubicMPS, String locationName) {
    final sev = _alertSeverity;
    if (sev == null) return null;
    return HazardAlert(
      hazard: AlertHazard.flood,
      severity: sev,
      titleEn: 'Riverine Flood $nameEn — $locationName',
      titleUr: 'دریائی سیلاب $nameUr — $locationName',
      bodyEn: actionEn,
      bodyUr: actionUr,
      detectedAt: DateTime.now(),
      triggerValue: dischargeCubicMPS,
    );
  }

  String ttsUtterance(double dischargeCubicMPS, bool isUrdu, String locationName) =>
      isUrdu
          ? '$locationName میں دریائی سیلاب۔ بہاؤ ${dischargeCubicMPS.round()} مکعب میٹر فی سیکنڈ۔ $nameUr۔ $actionUr'
          : 'River flood alert for $locationName. Discharge ${dischargeCubicMPS.round()} cubic metres per second. $nameEn. $actionEn';

  String shareText(double dischargeCubicMPS, String locationName) => '''
🇵🇰 حفاظت | Hifazat — دریائی سیلاب | River Flood
$locationName

بہاؤ: ${dischargeCubicMPS.round()} m³/s — $nameUr | $nameEn

⚠️ $actionUr
⚠️ $actionEn

یہ سرکاری انتباہات کا متبادل نہیں۔
Not a substitute for official warnings.
pmd.gov.pk | ndma.gov.pk''';
}

extension FlashFloodRiskInfo on FlashFloodRisk {
  String get nameEn => switch (this) {
        FlashFloodRisk.none => 'No Risk',
        FlashFloodRisk.elevated => 'Elevated',
        FlashFloodRisk.high => 'High',
        FlashFloodRisk.extreme => 'Extreme',
      };

  String get nameUr => switch (this) {
        FlashFloodRisk.none => 'کوئی خطرہ نہیں',
        FlashFloodRisk.elevated => 'بڑھتا خطرہ',
        FlashFloodRisk.high => 'زیادہ خطرہ',
        FlashFloodRisk.extreme => 'انتہائی خطرہ',
      };

  String get actionEn => switch (this) {
        FlashFloodRisk.none => 'No heavy rain detected upstream. No flash flood risk currently.',
        FlashFloodRisk.elevated =>
          'Moderate rain detected upstream. Stay alert for fast-rising water in valleys and near streams.',
        FlashFloodRisk.high =>
          'Heavy rain upstream. Water may rise fast — move to higher ground now. Do not cross flooded roads or streams.',
        FlashFloodRisk.extreme =>
          'Extreme rain upstream. Flash flood imminent. Move to highest ground immediately and call emergency services.',
      };

  String get actionUr => switch (this) {
        FlashFloodRisk.none => 'اوپری علاقے میں کوئی شدید بارش نہیں۔ فوری طوفانی سیلاب کا کوئی خطرہ نہیں۔',
        FlashFloodRisk.elevated =>
          'اوپری علاقے میں اعتدال پسند بارش۔ نالوں اور وادیوں میں پانی کی سطح پر نظر رکھیں۔',
        FlashFloodRisk.high =>
          'اوپری علاقے میں شدید بارش۔ پانی تیزی سے بڑھ سکتا ہے — ابھی اونچی جگہ پر جائیں۔ سیلابی سڑکیں اور نالے پار نہ کریں۔',
        FlashFloodRisk.extreme =>
          'اوپری علاقے میں انتہائی بارش۔ طوفانی سیلاب آنے والا ہے۔ فوری طور پر بلند ترین مقام پر جائیں اور امدادی خدمات کو اطلاع کریں۔',
      };

  AlertSeverity? get _alertSeverity => switch (this) {
        FlashFloodRisk.none || FlashFloodRisk.elevated => null,
        FlashFloodRisk.high => AlertSeverity.warning,
        FlashFloodRisk.extreme => AlertSeverity.danger,
      };

  HazardAlert? toHazardAlert(double maxPrecip6h, String locationName) {
    final sev = _alertSeverity;
    if (sev == null) return null;
    return HazardAlert(
      hazard: AlertHazard.flood,
      severity: sev,
      titleEn: 'Flash Flood $nameEn — $locationName',
      titleUr: 'طوفانی سیلاب $nameUr — $locationName',
      bodyEn: actionEn,
      bodyUr: actionUr,
      detectedAt: DateTime.now(),
      triggerValue: maxPrecip6h,
    );
  }

  String name(bool isUrdu) => isUrdu ? nameUr : nameEn;
  String action(bool isUrdu) => isUrdu ? actionUr : actionEn;

  String shareText(double maxPrecip6h, String locationName) => '''
🇵🇰 حفاظت | Hifazat — طوفانی سیلاب | Flash Flood
$locationName

اوپری بارش: ${maxPrecip6h.toStringAsFixed(1)} mm / 6h — $nameUr | $nameEn

⚠️ $actionUr
⚠️ $actionEn

یہ سرکاری انتباہات کا متبادل نہیں۔
Not a substitute for official warnings.
pmd.gov.pk | ndma.gov.pk''';

  String ttsUtterance(double maxPrecip6h, bool isUrdu, String locationName) =>
      isUrdu
          ? '$locationName کے اوپری علاقے میں ${maxPrecip6h.round()} ملی میٹر بارش۔ $nameUr۔ $actionUr'
          : 'Flash flood for $locationName. ${maxPrecip6h.round()} mm rain upstream. $nameEn. $actionEn';
}

// ── Rolling precipitation helper ──────────────────────────────────────────────

/// Returns the maximum rolling sum over [windowHours] consecutive hours.
/// Pure function — testable without any network or UI dependencies.
double maxRollingPrecip(List<double> hourlyMm, int windowHours) {
  if (hourlyMm.length < windowHours) return hourlyMm.fold(0, (a, b) => a + b);
  double best = 0;
  for (int i = 0; i <= hourlyMm.length - windowHours; i++) {
    double sum = 0;
    for (int j = i; j < i + windowHours; j++) {
      sum += hourlyMm[j];
    }
    if (sum > best) best = sum;
  }
  return best;
}

// ── Upstream coordinate generator ─────────────────────────────────────────────

class UpstreamCoord {
  final double lat;
  final double lon;
  final String label;
  const UpstreamCoord(this.lat, this.lon, this.label);
}

/// Generates 5 upstream sampling points north of [lat]/[lon].
///
/// **Why north?**  Pakistan's major rivers (Indus, Chenab, Jhelum, Ravi, Sutlej)
/// drain south/southwest from the Himalayas and Karakoram.  Upstream for almost
/// any Pakistani location means up-valley toward the mountains, which is
/// north or north-east.  The 0.1-0.3° offsets cover a 11–33 km catchment arc
/// that captures orographic rainfall on windward slopes before water reaches
/// the valley floor.
///
/// **Limitation**: In flat areas (lower Sindh, Cholistan) this heuristic is
/// less reliable because the elevation difference between the points will be
/// small.  The [FlashFloodAssessment.userIsInLowArea] flag accounts for this
/// by requiring the upstream point to be ≥ 20 m higher than the user.
List<UpstreamCoord> upstreamPoints(PinnedLocation location) {
  final lat = location.latitude;
  final lon = location.longitude;
  return [
    UpstreamCoord(lat + 0.10, lon,        'North +11 km'),
    UpstreamCoord(lat + 0.20, lon,        'North +22 km'),
    UpstreamCoord(lat + 0.10, lon + 0.10, 'Northeast +16 km'),
    UpstreamCoord(lat + 0.10, lon - 0.10, 'Northwest +16 km'),
    UpstreamCoord(lat + 0.30, lon,        'North +33 km'),
  ];
}
