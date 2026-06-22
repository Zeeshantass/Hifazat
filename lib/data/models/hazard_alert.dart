// Shared alert model consumed by Phase 5's background poller and local notifications.
// Created by pure threshold functions — no UI or network dependencies.

enum AlertHazard { airQuality, heat, flood }

/// Maps to notification channel priority in Phase 5.
enum AlertSeverity {
  caution,  // informational
  warning,  // moderate (AQI 151+, heat 40+°C)
  danger,   // high (AQI 201+, heat 46+°C)
  extreme,  // critical (AQI 301+, heat 54+°C)
}

class HazardAlert {
  final AlertHazard hazard;
  final AlertSeverity severity;
  final String titleEn;
  final String titleUr;
  final String bodyEn;
  final String bodyUr;
  final DateTime detectedAt;

  /// The raw measured value that triggered this alert (AQI integer, °C float, etc.)
  final double triggerValue;

  const HazardAlert({
    required this.hazard,
    required this.severity,
    required this.titleEn,
    required this.titleUr,
    required this.bodyEn,
    required this.bodyUr,
    required this.detectedAt,
    required this.triggerValue,
  });
}
