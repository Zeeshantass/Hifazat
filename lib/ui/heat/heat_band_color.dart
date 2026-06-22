import 'package:flutter/material.dart';

import 'package:hifazat/domain/heat_thresholds.dart';

extension HeatBandColor on HeatBand {
  Color get color => switch (this) {
        HeatBand.none => const Color(0xFF4CAF50),
        HeatBand.caution => const Color(0xFFFFC107),
        HeatBand.extremeCaution => const Color(0xFFFF9800),
        HeatBand.danger => const Color(0xFFE53935),
        HeatBand.extremeDanger => const Color(0xFF6A0000),
      };

  Color get onColor => switch (this) {
        HeatBand.none || HeatBand.caution => Colors.black87,
        _ => Colors.white,
      };
}
