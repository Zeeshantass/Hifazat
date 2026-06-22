import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/domain/flood_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/flood/flood_band_color.dart';
import 'package:hifazat/ui/widgets/disclaimer_footer.dart';

class FloodDetailScreen extends ConsumerWidget {
  final RiverineFloodData? riverine;
  final FlashFloodAssessment? flash;

  const FloodDetailScreen({super.key, this.riverine, this.flash});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isUrdu = ref.watch(languageProvider);
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    final riverineBand = riverine != null && riverine!.hasRiverReachData
        ? riverineBandFromData(riverine!)
        : FloodBand.normal;
    final flashRisk = flash != null
        ? flashRiskFromAssessment(flash!)
        : FlashFloodRisk.none;
    final worstColor = flashRisk.index >= FlashFloodRisk.high.index
        ? flashRisk.color
        : riverineBand.color;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: worstColor,
        foregroundColor: Colors.white,
        title: Text(
          s.flood,
          style: const TextStyle(fontWeight: FontWeight.bold),
          textDirection: textDir,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              final text = flashRisk.index >= FlashFloodRisk.high.index && flash != null
                  ? flashRisk.shareText(flash!.maxUpstreamPrecip6h, flash!.location.displayName)
                  : riverine != null
                      ? riverineBand.shareText(riverine!.peakForecastDischarge, riverine!.location.displayName)
                      : '';
              if (text.isNotEmpty) Share.share(text, subject: 'Hifazat Flood Alert');
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ── Flash flood section (more urgent — shown first if elevated) ───
          if (flash != null) ...[
            _FlashFloodSection(flash: flash!, risk: flashRisk, isUrdu: isUrdu, textDir: textDir),
            const Divider(height: 1),
          ],

          // ── Riverine section ──────────────────────────────────────────────
          if (riverine != null)
            _RiverineSection(riverine: riverine!, band: riverineBand, isUrdu: isUrdu, textDir: textDir),

          // ── No data state ─────────────────────────────────────────────────
          if (riverine == null && flash == null)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Icon(Icons.wifi_off_outlined, size: 56, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    isUrdu ? 'ڈیٹا لوڈ نہیں ہوا' : 'Data not available',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

          const DisclaimerFooter(),
        ],
      ),
    );
  }
}

// ── Flash flood section ───────────────────────────────────────────────────────

class _FlashFloodSection extends ConsumerWidget {
  final FlashFloodAssessment flash;
  final FlashFloodRisk risk;
  final bool isUrdu;
  final TextDirection textDir;

  const _FlashFloodSection({
    required this.flash,
    required this.risk,
    required this.isUrdu,
    required this.textDir,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tts = ref.read(ttsServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          color: risk.color,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.thunderstorm, color: risk.onColor, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isUrdu ? 'طوفانی سیلاب' : 'Flash Flood',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: risk.onColor),
                      textDirection: textDir,
                    ),
                  ),
                  // TTS
                  IconButton(
                    icon: Icon(Icons.volume_up_outlined, color: risk.onColor, size: 20),
                    onPressed: () async {
                      final text = risk.ttsUtterance(flash.maxUpstreamPrecip6h, isUrdu, flash.location.displayName);
                      final urduOk = await tts.isUrduAvailable();
                      await tts.speak(text, preferUrdu: isUrdu && urduOk);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                risk.name(isUrdu),
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: risk.onColor),
                textDirection: textDir,
              ),
              const SizedBox(height: 4),
              Text(
                'max ${flash.maxUpstreamPrecip6h.toStringAsFixed(1)} mm / 6h upstream',
                style: TextStyle(color: risk.onColor.withAlpha(200), fontSize: 13),
              ),
            ],
          ),
        ),

        // Action card
        _ActionCard(text: risk.action(isUrdu), color: risk.color, textDir: textDir),

        // Upstream points table
        _SectionHeader(text: isUrdu ? 'اوپری علاقوں کی بارش' : 'Upstream Precipitation', textDir: textDir),
        ...flash.upstreamPoints.map((p) => _UpstreamRow(point: p, isUrdu: isUrdu, textDir: textDir)),

        // Elevation context
        if (flash.userElevationM != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              isUrdu
                  ? 'آپ کی بلندی: ${flash.userElevationM!.round()} میٹر'
                  : 'Your elevation: ${flash.userElevationM!.round()} m',
              style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
              textDirection: textDir,
            ),
          ),

        // Algorithm explanation
        _SectionHeader(text: isUrdu ? 'الگورتھم کی وضاحت' : 'How this works', textDir: textDir),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            isUrdu
                ? 'ہم آپ کے مقام سے 11–33 کلومیٹر شمال میں بارش کا اندازہ لگاتے ہیں۔ پاکستان کے دریا شمال سے جنوب بہتے ہیں، اس لیے اوپری بارش تیزی سے نیچے آ سکتی ہے۔ اگر اوپری علاقہ آپ سے 20 میٹر اونچا ہو اور وہاں 50 ملی میٹر/6 گھنٹے سے زیادہ بارش ہو تو ہم انتباہ دیتے ہیں۔ ہموار علاقوں میں یہ اندازہ کم قابل اعتماد ہے۔'
                : 'We sample precipitation 11–33 km north of your location. Pakistan\'s rivers drain south from the mountains, so upstream rain can arrive quickly. Alert fires when ≥ 50 mm/6 h is forecast upstream AND at least one upstream point is ≥ 20 m higher than your location. In flat terrain this heuristic is less reliable.',
            style: const TextStyle(fontSize: 12, color: Color(0xFF616161)),
            textDirection: textDir,
          ),
        ),
      ],
    );
  }
}

class _UpstreamRow extends StatelessWidget {
  final UpstreamPoint point;
  final bool isUrdu;
  final TextDirection textDir;

  const _UpstreamRow({required this.point, required this.isUrdu, required this.textDir});

  @override
  Widget build(BuildContext context) {
    final p6h = point.precip6hMax;
    final isAlert = p6h != null && p6h >= 50;
    return ListTile(
      dense: true,
      leading: Icon(
        isAlert ? Icons.water_drop : Icons.water_drop_outlined,
        color: isAlert ? Colors.blue[700] : Colors.grey,
        size: 20,
      ),
      title: Text(point.label,
          style: TextStyle(
              fontSize: 13, fontWeight: isAlert ? FontWeight.bold : FontWeight.normal)),
      subtitle: point.elevationM != null
          ? Text(
              isUrdu
                  ? 'بلندی: ${point.elevationM!.round()} م'
                  : 'Elevation: ${point.elevationM!.round()} m',
              style: const TextStyle(fontSize: 11))
          : null,
      trailing: p6h != null
          ? Text(
              '${p6h.toStringAsFixed(1)} mm/6h',
              style: TextStyle(
                  fontSize: 12,
                  color: isAlert ? Colors.blue[700] : Colors.grey,
                  fontWeight: isAlert ? FontWeight.bold : FontWeight.normal),
            )
          : const Text('—', style: TextStyle(color: Colors.grey)),
    );
  }
}

// ── Riverine section ──────────────────────────────────────────────────────────

class _RiverineSection extends StatelessWidget {
  final RiverineFloodData riverine;
  final FloodBand band;
  final bool isUrdu;
  final TextDirection textDir;

  const _RiverineSection({
    required this.riverine,
    required this.band,
    required this.isUrdu,
    required this.textDir,
  });

  @override
  Widget build(BuildContext context) {
    if (!riverine.hasRiverReachData) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          isUrdu
              ? 'اس مقام کے لیے دریائی ڈیٹا دستیاب نہیں۔ NDMA / PDMA سے اطلاعات لیں۔'
              : 'No river reach data available for this location. Check NDMA / PDMA for official flood guidance.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF616161)),
          textDirection: textDir,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          color: band.color.withAlpha(40),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            textDirection: textDir,
            children: [
              Icon(Icons.water_outlined, color: band.color, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu ? 'دریائی سیلاب' : 'Riverine Flood',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      textDirection: textDir,
                    ),
                    if (riverine.peakForecastDayIndex != null)
                      Text(
                        isUrdu
                            ? 'عروج: ${_dayLabel(riverine.peakForecastDayIndex!, isUrdu)}'
                            : 'Peak: ${_dayLabel(riverine.peakForecastDayIndex!, isUrdu)}',
                        style: TextStyle(fontSize: 12, color: band.color),
                        textDirection: textDir,
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: band.color,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  band.name(isUrdu),
                  style: TextStyle(
                    color: band.onColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),

        _ActionCard(text: band.action(isUrdu), color: band.color, textDir: textDir),

        // At risk list
        if (band.atRisk(isUrdu).isNotEmpty) ...[
          _SectionHeader(
            text: isUrdu ? 'خطرے میں کون؟' : "Who's most at risk?",
            textDir: textDir,
          ),
          ...band.atRisk(isUrdu).map((item) => ListTile(
                dense: true,
                leading: Icon(Icons.person_outline, color: band.color, size: 20),
                title: Text(item, textDirection: textDir),
              )),
        ],

        // 7-day discharge chart
        if (riverine.forecast.isNotEmpty) ...[
          _SectionHeader(
            text: isUrdu ? '7 دن کی دریائی پیش گوئی' : '7-Day Discharge Forecast',
            textDir: textDir,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: _DischargeChart(
              forecast: riverine.forecast,
              historical: riverine.historical,
              band: band,
              historicalMax: riverine.historicalMaxDischarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              isUrdu
                  ? 'بہاؤ: مکعب میٹر فی سیکنڈ (m³/s) | ماخذ: Open-Meteo / GloFAS'
                  : 'Discharge in m³/s (cubic metres/second) | Source: Open-Meteo / GloFAS',
              style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
              textDirection: textDir,
            ),
          ),
        ],
      ],
    );
  }

  String _dayLabel(int daysFromToday, bool isUrdu) {
    if (daysFromToday == 0) return isUrdu ? 'آج' : 'Today';
    if (daysFromToday == 1) return isUrdu ? 'کل' : 'Tomorrow';
    return isUrdu ? '$daysFromToday دن بعد' : 'In $daysFromToday days';
  }
}

// ── 7-day discharge bar chart ─────────────────────────────────────────────────

class _DischargeChart extends StatelessWidget {
  final List<DailyDischargePoint> forecast;
  final List<DailyDischargePoint> historical;
  final FloodBand band;
  final double? historicalMax;

  const _DischargeChart({
    required this.forecast,
    required this.historical,
    required this.band,
    this.historicalMax,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return SizedBox(
      height: 100,
      child: CustomPaint(
        painter: _DischargePainter(
          forecast: forecast,
          historicalMax: historicalMax,
          today: today,
          band: band,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _DischargePainter extends CustomPainter {
  final List<DailyDischargePoint> forecast;
  final double? historicalMax;
  final DateTime today;
  final FloodBand band;

  const _DischargePainter({
    required this.forecast,
    required this.historicalMax,
    required this.today,
    required this.band,
  });

  static const double _labelH = 16;

  @override
  void paint(Canvas canvas, Size size) {
    if (forecast.isEmpty) return;

    final chartH = size.height - _labelH;
    final n = forecast.length;
    final barW = size.width / n;

    final maxVal = forecast
        .map((p) => p.dischargeCubicMPS)
        .reduce((a, b) => a > b ? a : b);
    final yMax = (historicalMax != null && historicalMax! > maxVal)
        ? historicalMax!
        : maxVal * 1.2;

    // Historical max threshold line
    if (historicalMax != null && historicalMax! > 0 && yMax > 0) {
      final lineY = chartH * (1 - historicalMax! / yMax);
      canvas.drawLine(
        Offset(0, lineY), Offset(size.width, lineY),
        Paint()
          ..color = const Color(0x88E53935)
          ..strokeWidth = 0.8,
      );
    }

    // Bars
    for (int i = 0; i < n; i++) {
      final d = forecast[i].dischargeCubicMPS;
      final pct = yMax > 0 ? (d / yMax).clamp(0.02, 1.0) : 0.02;
      final h = pct * chartH;
      final left = i * barW;
      final rect = Rect.fromLTWH(left + 1, chartH - h, barW - 2, h);
      final isToday = _isToday(forecast[i].date, today);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..color = band.color.withAlpha(isToday ? 255 : 180),
      );

      if (isToday) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          Paint()
            ..color = Colors.black87
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }

    // Day labels
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    for (int i = 0; i < n; i++) {
      final day = forecast[i].date;
      final label = _isToday(day, today) ? 'Now' : dayNames[day.weekday - 1];
      final x = i * barW + barW / 2;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: _isToday(day, today) ? const Color(0xFF1565C0) : const Color(0xFF9E9E9E),
            fontSize: 9,
            fontWeight: _isToday(day, today) ? FontWeight.bold : FontWeight.normal,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, chartH + 2));
    }
  }

  bool _isToday(DateTime d, DateTime today) =>
      d.year == today.year && d.month == today.month && d.day == today.day;

  @override
  bool shouldRepaint(_DischargePainter old) =>
      old.forecast != forecast || old.historicalMax != historicalMax;
}

// ── Shared sub-widgets ────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  final TextDirection textDir;
  const _SectionHeader({required this.text, required this.textDir});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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

class _ActionCard extends StatelessWidget {
  final String text;
  final Color color;
  final TextDirection textDir;
  const _ActionCard(
      {required this.text, required this.color, required this.textDir});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(80)),
        ),
        child: Text(
          text,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: color),
          textDirection: textDir,
        ),
      );
}
