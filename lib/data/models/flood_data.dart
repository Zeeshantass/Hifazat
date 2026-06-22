import 'package:hifazat/data/models/pinned_location.dart';

// ── Riverine ──────────────────────────────────────────────────────────────────

class DailyDischargePoint {
  final DateTime date;

  /// River discharge in m³/s (cubic metres per second).
  final double dischargeCubicMPS;

  const DailyDischargePoint({
    required this.date,
    required this.dischargeCubicMPS,
  });
}

class RiverineFloodData {
  final PinnedLocation location;
  final DateTime fetchedAt;

  /// Forward 7-day discharge forecast (day 0 = today).
  final List<DailyDischargePoint> forecast;

  /// Past 7-day discharge (used to derive a seasonal baseline; may be empty).
  final List<DailyDischargePoint> historical;

  /// Climatological max discharge (m³/s) if the API returned it; null otherwise.
  final double? historicalMaxDischarge;

  /// Climatological mean discharge (m³/s) if the API returned it; null otherwise.
  final double? historicalMeanDischarge;

  /// Peak discharge value across the 7-day forecast window.
  final double peakForecastDischarge;

  /// Index into [forecast] where the peak occurs (0 = today).
  final int? peakForecastDayIndex;

  /// False when no GloFAS river reach covers this location.
  final bool hasRiverReachData;

  const RiverineFloodData({
    required this.location,
    required this.fetchedAt,
    required this.forecast,
    this.historical = const [],
    this.historicalMaxDischarge,
    this.historicalMeanDischarge,
    required this.peakForecastDischarge,
    this.peakForecastDayIndex,
    required this.hasRiverReachData,
  });
}

// ── Flash flood ───────────────────────────────────────────────────────────────

class UpstreamPoint {
  /// Human-readable label, e.g. "North +11 km".
  final String label;
  final double latitude;
  final double longitude;

  /// Elevation in metres (from Open-Meteo elevation API).
  final double? elevationM;

  /// Maximum rolling 6-hour precipitation sum (mm) in the next 48 h.
  final double? precip6hMax;

  /// Maximum rolling 12-hour precipitation sum (mm) in the next 48 h.
  final double? precip12hMax;

  const UpstreamPoint({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.elevationM,
    this.precip6hMax,
    this.precip12hMax,
  });

  bool get isHeavyRain6h => (precip6hMax ?? 0) >= 50;
  bool get isHeavyRain12h => (precip12hMax ?? 0) >= 75;
}

class FlashFloodAssessment {
  final PinnedLocation location;
  final DateTime fetchedAt;

  /// User's ground elevation (m).  Null if elevation API failed.
  final double? userElevationM;

  /// The 5 upstream sampling points checked.
  final List<UpstreamPoint> upstreamPoints;

  /// Maximum 6-hour precipitation found across all upstream points.
  final double maxUpstreamPrecip6h;

  /// Label of the upstream point that triggered the alert (or null).
  final String? triggerPointLabel;

  const FlashFloodAssessment({
    required this.location,
    required this.fetchedAt,
    this.userElevationM,
    required this.upstreamPoints,
    required this.maxUpstreamPrecip6h,
    this.triggerPointLabel,
  });

  /// True when at least one upstream point is higher than the user.
  bool get userIsInLowArea {
    if (userElevationM == null) return false;
    return upstreamPoints.any(
      (p) => p.elevationM != null && p.elevationM! > userElevationM! + 20,
    );
  }
}
