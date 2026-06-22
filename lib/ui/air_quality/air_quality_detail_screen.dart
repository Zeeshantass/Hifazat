import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:hifazat/data/models/air_quality_data.dart';
import 'package:hifazat/domain/aqi_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/air_quality/aqi_band_color.dart';
import 'package:hifazat/ui/widgets/disclaimer_footer.dart';

class AirQualityDetailScreen extends ConsumerWidget {
  final AirQualityData data;
  const AirQualityDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isUrdu = ref.watch(languageProvider);
    final band = aqiBandFor(data.currentAqi);
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: band.color,
        foregroundColor: band.onColor,
        title: Text(
          s.airQuality,
          textDirection: textDir,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: band.onColor,
          ),
        ),
        actions: [
          // Share
          IconButton(
            icon: Icon(Icons.share_outlined, color: band.onColor),
            onPressed: () {
              final text = band.shareText(
                data.currentAqi,
                data.currentPm25,
                data.location.displayName,
              );
              Share.share(text, subject: 'Hifazat Air Quality Alert');
            },
          ),
          // TTS
          _DetailTtsButton(data: data, band: band),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ── Hero AQI number ───────────────────────────────────────────────
          Container(
            color: band.color,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              children: [
                Text(
                  '${data.currentAqi}',
                  style: TextStyle(
                    fontSize: 88,
                    fontWeight: FontWeight.w200,
                    color: band.onColor,
                    height: 1,
                    letterSpacing: -3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'AQI',
                  style: TextStyle(
                      fontSize: 14,
                      color: band.onColor.withAlpha(180),
                      letterSpacing: 2),
                ),
                const SizedBox(height: 8),
                Text(
                  band.name(isUrdu),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: band.onColor,
                  ),
                  textDirection: textDir,
                ),
                const SizedBox(height: 4),
                Text(
                  band.name(!isUrdu),
                  style: TextStyle(
                    fontSize: 14,
                    color: band.onColor.withAlpha(180),
                  ),
                  textDirection: isUrdu ? TextDirection.ltr : TextDirection.rtl,
                ),
              ],
            ),
          ),

          // ── Action card ───────────────────────────────────────────────────
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: band.color.withAlpha(18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: band.color.withAlpha(80)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  band.action(isUrdu),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: band.color,
                  ),
                  textDirection: textDir,
                ),
                if (isUrdu) ...[
                  const SizedBox(height: 6),
                  Text(
                    band.actionEn,
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey[700]),
                  ),
                ],
              ],
            ),
          ),

          // ── Metrics row ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'PM2.5',
                    value: '${data.currentPm25.toStringAsFixed(1)} µg/m³',
                    sublabel: isUrdu ? 'باریک ذرات' : 'Fine particles',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    label: 'PM10',
                    value: '${data.currentPm10.toStringAsFixed(1)} µg/m³',
                    sublabel: isUrdu ? 'موٹے ذرات' : 'Coarse particles',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Who's at risk ─────────────────────────────────────────────────
          if (band.atRisk(isUrdu).isNotEmpty) ...[
            _SectionHeader(
              text: isUrdu ? 'خطرے میں کون؟' : "Who's most at risk?",
              textDir: textDir,
            ),
            ...band.atRisk(isUrdu).map(
                  (item) => ListTile(
                    dense: true,
                    leading: Icon(Icons.person_outline,
                        color: band.color, size: 20),
                    title: Text(item, textDirection: textDir),
                  ),
                ),
            const SizedBox(height: 8),
          ],

          // ── 24-hour AQI trend ─────────────────────────────────────────────
          if (data.hourlyPoints.isNotEmpty) ...[
            _SectionHeader(
              text: isUrdu ? 'آج کا AQI رجحان' : "Today's AQI Trend",
              textDir: textDir,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _AqiChart(points: data.hourlyPoints),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.circle, color: band.color, size: 10),
                  const SizedBox(width: 4),
                  Text(
                    isUrdu ? 'موجودہ گھنٹہ' : 'Current hour',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const Spacer(),
                  Container(
                    width: 20,
                    height: 2,
                    color: Colors.red[300],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isUrdu ? 'انتباہ کی حد (AQI 150)' : 'Alert threshold (AQI 150)',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          const DisclaimerFooter(),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  final TextDirection textDir;
  const _SectionHeader({required this.text, required this.textDir});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Color(0xFF424242)),
        textDirection: textDir,
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String sublabel;
  const _MetricTile({
    required this.label,
    required this.value,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Color(0xFF616161))),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16)),
          Text(sublabel,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}

// ── AQI bar chart (CustomPainter, no external packages) ──────────────────────

class _AqiChart extends StatelessWidget {
  final List<HourlyAqiPoint> points;
  const _AqiChart({required this.points});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: CustomPaint(
        painter: _AqiBarPainter(
          points: points,
          currentHour: DateTime.now().hour,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _AqiBarPainter extends CustomPainter {
  final List<HourlyAqiPoint> points;
  final int currentHour;

  const _AqiBarPainter({required this.points, required this.currentHour});

  static const double _maxAqi = 400;
  static const double _labelH = 16;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final chartH = size.height - _labelH;
    final barW = size.width / points.length;

    // Alert threshold line at AQI=150
    final threshY = chartH * (1 - 150 / _maxAqi);
    canvas.drawLine(
      Offset(0, threshY),
      Offset(size.width, threshY),
      Paint()
        ..color = const Color(0x88E53935)
        ..strokeWidth = 1.0,
    );

    // Bars
    for (int i = 0; i < points.length; i++) {
      final aqi = points[i].aqi;
      final pct = (aqi / _maxAqi).clamp(0.03, 1.0);
      final h = pct * chartH;
      final left = i * barW;
      final rect = Rect.fromLTWH(left + 0.5, chartH - h, barW - 1, h);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        Paint()..color = _bandColor(aqiBandFor(aqi)),
      );

      if (points[i].time.hour == currentHour) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(2)),
          Paint()
            ..color = Colors.black87
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }

    // Hour labels at 0:00, 6:00, 12:00, 18:00
    for (final h in const [0, 6, 12, 18]) {
      if (h >= points.length) continue;
      final x = h * barW + 1;
      final tp = TextPainter(
        text: TextSpan(
          text: '$h:00',
          style: const TextStyle(
              color: Color(0xFF9E9E9E), fontSize: 9, height: 1),
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout();
      tp.paint(canvas, Offset(x, chartH + 2));
    }
  }

  Color _bandColor(AqiBand band) => switch (band) {
        AqiBand.good => const Color(0xFF4CAF50),
        AqiBand.moderate => const Color(0xFFFFC107),
        AqiBand.sensitiveGroups => const Color(0xFFFF9800),
        AqiBand.unhealthy => const Color(0xFFE53935),
        AqiBand.veryUnhealthy => const Color(0xFF8E24AA),
        AqiBand.hazardous => const Color(0xFF6A0000),
      };

  @override
  bool shouldRepaint(_AqiBarPainter old) =>
      old.points != points || old.currentHour != currentHour;
}

// ── Detail-screen TTS button ──────────────────────────────────────────────────

class _DetailTtsButton extends ConsumerWidget {
  final AirQualityData data;
  final AqiBand band;
  const _DetailTtsButton({required this.data, required this.band});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    final tts = ref.read(ttsServiceProvider);

    return IconButton(
      icon: Icon(Icons.volume_up_outlined, color: band.onColor),
      onPressed: () async {
        final text = band.ttsUtterance(
          data.currentAqi,
          isUrdu,
          data.location.displayName,
        );
        final urduOk = await tts.isUrduAvailable();
        if (!urduOk && isUrdu && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Urdu voice not installed on this device — reading in English.\n'
                'اردو آواز دستیاب نہیں — انگریزی میں پڑھ رہے ہیں۔',
              ),
              duration: Duration(seconds: 4),
            ),
          );
        }
        await tts.speak(text, preferUrdu: isUrdu && urduOk);
      },
    );
  }
}
