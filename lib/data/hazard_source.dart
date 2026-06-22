import 'package:hifazat/data/models/air_quality_data.dart';
import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/data/models/weather_data.dart';

/// Base contract shared by all hazard data providers.
/// Each implementation must declare its id and Open-Meteo CC BY 4.0 attribution.
abstract class HazardSource {
  String get id;
  String get attributionName;
  String get attributionUrl;
}

/// Phase 1: current temperature + apparent temperature.
/// Implemented by [OpenMeteoWeatherClient].
abstract class WeatherSource implements HazardSource {
  Future<WeatherData> fetchWeather(PinnedLocation location);
}

/// Phase 2: AQI (pm2_5, pm10, us_aqi).
/// Implemented by [OpenMeteoAirQualityClient].
/// Swap in a different source without touching UI — just implement this interface.
abstract class AirQualitySource implements HazardSource {
  Future<AirQualityData> fetchAirQuality(PinnedLocation location);
}

/// Phase 4: riverine discharge forecast.
/// Implemented by [OpenMeteoFloodClient].
///
/// **Flood Hub seam**: swap the concrete class in [floodSourceProvider]
/// (providers.dart) — this interface and all UI code are unchanged.
abstract class FloodSource implements HazardSource {
  Future<RiverineFloodData> fetchFlood(PinnedLocation location);
}
