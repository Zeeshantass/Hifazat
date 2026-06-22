import 'package:hifazat/data/models/pinned_location.dart';

class HourlyHeatPoint {
  final DateTime time;
  final double apparentTempC;

  const HourlyHeatPoint({
    required this.time,
    required this.apparentTempC,
  });
}

class WeatherData {
  final PinnedLocation location;
  final DateTime fetchedAt;
  final DateTime measurementTime;
  final double temperatureCelsius;
  final double apparentTemperatureCelsius;

  /// Hourly apparent temperature for today — used by the Heat detail chart.
  /// Empty list when hourly data is unavailable.
  final List<HourlyHeatPoint> hourlyApparentTemps;

  const WeatherData({
    required this.location,
    required this.fetchedAt,
    required this.measurementTime,
    required this.temperatureCelsius,
    required this.apparentTemperatureCelsius,
    this.hourlyApparentTemps = const [],
  });
}
