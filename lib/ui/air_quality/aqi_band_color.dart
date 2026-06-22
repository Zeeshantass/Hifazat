import 'package:flutter/material.dart';

import 'package:hifazat/domain/aqi_thresholds.dart';

extension AqiBandColor on AqiBand {
  Color get color => switch (this) {
        AqiBand.good => const Color(0xFF4CAF50),
        AqiBand.moderate => const Color(0xFFFFC107),
        AqiBand.sensitiveGroups => const Color(0xFFFF9800),
        AqiBand.unhealthy => const Color(0xFFE53935),
        AqiBand.veryUnhealthy => const Color(0xFF8E24AA),
        AqiBand.hazardous => const Color(0xFF6A0000),
      };

  /// Text colour that contrasts against [color].
  Color get onColor => switch (this) {
        AqiBand.good || AqiBand.moderate => Colors.black87,
        _ => Colors.white,
      };
}
