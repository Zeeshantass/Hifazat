import 'package:flutter/material.dart';
import 'package:hifazat/domain/flood_thresholds.dart';

extension FloodBandColor on FloodBand {
  Color get color => switch (this) {
        FloodBand.normal => const Color(0xFF4CAF50),
        FloodBand.watch => const Color(0xFFFFC107),
        FloodBand.warning => const Color(0xFFFF9800),
        FloodBand.danger => const Color(0xFFE53935),
      };

  Color get onColor => switch (this) {
        FloodBand.normal || FloodBand.watch => Colors.black87,
        _ => Colors.white,
      };
}

extension FlashFloodRiskColor on FlashFloodRisk {
  Color get color => switch (this) {
        FlashFloodRisk.none => const Color(0xFF4CAF50),
        FlashFloodRisk.elevated => const Color(0xFFFFC107),
        FlashFloodRisk.high => const Color(0xFFFF9800),
        FlashFloodRisk.extreme => const Color(0xFFE53935),
      };

  Color get onColor => switch (this) {
        FlashFloodRisk.none || FlashFloodRisk.elevated => Colors.black87,
        _ => Colors.white,
      };
}
