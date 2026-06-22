import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:hifazat/data/models/weather_data.dart';
import 'package:hifazat/domain/heat_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/heat/heat_band_color.dart';
import 'package:hifazat/ui/widgets/disclaimer_footer.dart';

class HeatDetailScreen extends ConsumerWidget {
  final WeatherData data;
  const HeatDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isUrdu = ref.watch(languageProvider);
    final band = heatBandFor(data.apparentTemperatureCelsius);
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: band.color,
        foregroundColor: band.onColor,
        title: Text(
          s.heat,
          style:
              TextStyle(fontWeight: FontWeight.bold, color: band.onColor),
          textDirection: textDir,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share_outlined, color: band.onColor),
            onPressed: () => Share.share(
              band.shareText(
                data.apparentTemperatureCelsius,
                data.location.displayName,
              ),
              subject: 'Hifazat Heat Alert',
            ),
          ),
          _AppBarTtsButton(data: data, band: band),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ── Hero ─────────────────────────────────────────────────────────
          Container(
            color: band.color,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              children: [
                Text(
                  '${data.apparentTemperatureCelsius.round()}°C',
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
                  isUrdu ? 'گرمی کا احساس' : 'Heat index',
                  style: TextStyle(
                      fontSize: 13,
                      color: band.onColor.withAlpha(180),
                      letterSpacing: 1),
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
                      color: band.onColor.withAlpha(180)),
                  textDirection:
                      isUrdu ? TextDirection.ltr : TextDirection.rtl,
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

          // ── Who's most at risk ────────────────────────────────────────────
          if (band.atRisk(isUrdu).isNotEmpty) ...[
            _SectionHeader(
              text: isUrdu ? 'خطرے میں کون؟' : "Who's most at risk?",
              textDir: textDir,
            ),
            ...band.atRisk(isUrdu).map(
                  (item) => ListTile(
                    dense: true,
                    leading:
                        Icon(Icons.person_outline, color: band.color, size: 20),
                    title: Text(item, textDirection: textDir),
                  ),
                ),
            const SizedBox(height: 8),
          ],

          // ── Today's heat-index curve ──────────────────────────────────────
          if (data.hourlyApparentTemps.isNotEmpty) ...[
            _SectionHeader(
              text: isUrdu
                  ? 'آج کی گرمی کا رجحان'
                  : "Today's Heat Index Trend",
              textDir: textDir,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _HeatLineChart(points: data.hourlyApparentTemps),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.deepOrange,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isUrdu ? 'موجودہ گھنٹہ' : 'Current hour',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            // Band legend
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: _BandLegend(isUrdu: isUrdu),
            ),
            const SizedBox(height: 8),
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
  Widget build(BuildContext context) => Padding(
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

class _BandLegend extends StatelessWidget {
  final bool isUrdu;
  const _BandLegend({required this.isUrdu});

  @override
  Widget build(BuildContext context) {
    final bands = [
      (HeatBand.none, '< 32°C'),
      (HeatBand.caution, '32–40°C'),
      (HeatBand.extremeCaution, '40–46°C'),
      (HeatBand.danger, '46–54°C'),
      (HeatBand.extremeDanger, '54+°C'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: bands
          .map((e) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 10,
                      height: 10,
                      color: e.$1.color),
                  const SizedBox(width: 3),
                  Text(
                    '${e.$1.name(isUrdu)} ${e.$2}',
                    style:
                        const TextStyle(fontSize: 10, color: Color(0xFF757575)),
                  ),
                ],
              ))
          .toList(),
    );
  }
}

// ── Heat line chart (CustomPainter) ──────────────────────────────────────────

class _HeatLineChart extends StatelessWidget {
  final List<HourlyHeatPoint> points;
  const _HeatLineChart({required this.points});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: CustomPaint(
        painter: _HeatLinePainter(
          points: points,
          currentHour: DateTime.now().hour,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _HeatLinePainter extends CustomPainter {
  final List<HourlyHeatPoint> points;
  final int currentHour;

  const _HeatLinePainter({required this.points, required this.currentHour});

  static const double _minTemp = 15;
  static const double _maxTemp = 62;
  static const double _labelH = 16;

  double _ty(double temp, double chartH) =>
      chartH * (1.0 - (temp - _minTemp) / (_maxTemp - _minTemp));

  double _tx(int index, double width) {
    if (points.length <= 1) return 0;
    return points[index].time.hour / 23.0 * width;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final chartH = size.height - _labelH;

    // ── Coloured background bands ────────────────────────────────────────────
    final bands = [
      (_minTemp, 32.0, const Color(0x1A9E9E9E)),
      (32.0, 40.0, const Color(0x1AFFC107)),
      (40.0, 46.0, const Color(0x1AFF9800)),
      (46.0, 54.0, const Color(0x1AE53935)),
      (54.0, _maxTemp, const Color(0x1A6A0000)),
    ];
    for (final (lo, hi, color) in bands) {
      final top = _ty(hi, chartH).clamp(0.0, chartH);
      final bot = _ty(lo, chartH).clamp(0.0, chartH);
      canvas.drawRect(
        Rect.fromLTWH(0, top, size.width, bot - top),
        Paint()..color = color,
      );
    }

    // ── Threshold lines at 32, 40, 46, 54 °C ────────────────────────────────
    for (final t in const [32.0, 40.0, 46.0, 54.0]) {
      canvas.drawLine(
        Offset(0, _ty(t, chartH)),
        Offset(size.width, _ty(t, chartH)),
        Paint()
          ..color = const Color(0x55888888)
          ..strokeWidth = 0.7,
      );
    }

    // ── Line ─────────────────────────────────────────────────────────────────
    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = _tx(i, size.width);
      final y = _ty(points[i].apparentTempC, chartH);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFE64A19)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // ── Current hour dot ─────────────────────────────────────────────────────
    final ci = points.indexWhere((p) => p.time.hour == currentHour);
    if (ci >= 0) {
      final cx = _tx(ci, size.width);
      final cy = _ty(points[ci].apparentTempC, chartH);
      canvas.drawCircle(Offset(cx, cy), 5, Paint()..color = const Color(0xFFE64A19));
      canvas.drawCircle(
        Offset(cx, cy),
        5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // ── Y-axis labels (threshold temps) ──────────────────────────────────────
    for (final t in const [32, 40, 46, 54]) {
      final y = _ty(t.toDouble(), chartH);
      if (y < 0 || y > chartH) continue;
      final tp = TextPainter(
        text: TextSpan(
          text: '$t°',
          style: const TextStyle(
              color: Color(0xFF9E9E9E), fontSize: 9, height: 1),
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout();
      tp.paint(canvas, Offset(2, y - 6));
    }

    // ── X-axis hour labels ────────────────────────────────────────────────────
    for (final h in const [0, 6, 12, 18]) {
      final idx = points.indexWhere((p) => p.time.hour == h);
      if (idx < 0) continue;
      final x = _tx(idx, size.width);
      final tp = TextPainter(
        text: TextSpan(
          text: '$h:00',
          style: const TextStyle(
              color: Color(0xFF9E9E9E), fontSize: 9, height: 1),
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout();
      tp.paint(canvas, Offset(x + 1, chartH + 2));
    }
  }

  @override
  bool shouldRepaint(_HeatLinePainter old) =>
      old.points != points || old.currentHour != currentHour;
}

// ── AppBar TTS button ─────────────────────────────────────────────────────────

class _AppBarTtsButton extends ConsumerWidget {
  final WeatherData data;
  final HeatBand band;
  const _AppBarTtsButton({required this.data, required this.band});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    final tts = ref.read(ttsServiceProvider);
    return IconButton(
      icon: Icon(Icons.volume_up_outlined, color: band.onColor),
      onPressed: () async {
        final text = band.ttsUtterance(
          data.apparentTemperatureCelsius,
          isUrdu,
          data.location.displayName,
        );
        final urduOk = await tts.isUrduAvailable();
        if (!urduOk && isUrdu && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Urdu voice not installed — reading in English.\n'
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
