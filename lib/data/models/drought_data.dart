import 'package:hifazat/data/models/pinned_location.dart';

enum DroughtLevel { surplus, normal, mild, moderate, severe }

class DroughtData {
  final PinnedLocation location;
  final DateTime fetchedAt;

  /// Total precipitation in the past 30 days (mm).
  final double recentPrecipMm;

  /// Total forecast precipitation for the next 7 days (mm).
  final double forecastPrecipMm;

  /// Pakistan seasonal 30-day baseline for the current month (mm).
  final double baselineMm;

  final DroughtLevel level;

  const DroughtData({
    required this.location,
    required this.fetchedAt,
    required this.recentPrecipMm,
    required this.forecastPrecipMm,
    required this.baselineMm,
    required this.level,
  });

  double get deficitPct {
    if (baselineMm <= 0) return 0;
    return ((baselineMm - recentPrecipMm) / baselineMm * 100).clamp(-100, 100);
  }
}
