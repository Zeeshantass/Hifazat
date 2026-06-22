import 'package:hifazat/data/models/pinned_location.dart';

class HourlyAqiPoint {
  final DateTime time;
  final int aqi;
  final double pm25;
  final double pm10;

  const HourlyAqiPoint({
    required this.time,
    required this.aqi,
    required this.pm25,
    required this.pm10,
  });
}

class AirQualityData {
  final PinnedLocation location;
  final DateTime fetchedAt;
  final int currentAqi;
  final double currentPm25;
  final double currentPm10;

  /// All available hourly points for today (may be 0-24 entries).
  final List<HourlyAqiPoint> hourlyPoints;

  const AirQualityData({
    required this.location,
    required this.fetchedAt,
    required this.currentAqi,
    required this.currentPm25,
    required this.currentPm10,
    required this.hourlyPoints,
  });
}
