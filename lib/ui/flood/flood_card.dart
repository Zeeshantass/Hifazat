import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/data/models/flood_data.dart';
import 'package:hifazat/domain/flood_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/flood/flood_band_color.dart';
import 'package:hifazat/ui/flood/flood_detail_screen.dart';

class FloodCard extends ConsumerWidget {
  const FloodCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isUrdu = ref.watch(languageProvider);
    final riverineAsync = ref.watch(riverineFloodProvider);
    final flashAsync = ref.watch(flashFloodProvider);
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    // Show loading if either data stream hasn't resolved yet
    if (riverineAsync.isLoading && flashAsync.isLoading) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.water, size: 28, color: HifazatTheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(s.flood)),
              const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
        ),
      );
    }

    final riverine = riverineAsync.valueOrNull;
    final flash = flashAsync.valueOrNull;

    final riverineBand = riverine != null && riverine.hasRiverReachData
        ? riverineBandFromData(riverine)
        : FloodBand.normal;
    final flashRisk = flash != null
        ? flashRiskFromAssessment(flash)
        : FlashFloodRisk.none;

    // Pick the worst of the two for the card header colour
    final worstColor = flashRisk.index >= FlashFloodRisk.high.index
        ? flashRisk.color
        : riverineBand.color;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FloodDetailScreen(
              riverine: riverine,
              flash: flash,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 6, color: worstColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      const Icon(Icons.water,
                          color: HifazatTheme.primary, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.flood,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: HifazatTheme.primary,
                          ),
                          textDirection: textDir,
                        ),
                      ),
                      _TtsButton(
                          riverineBand: riverineBand,
                          flashRisk: flashRisk,
                          riverine: riverine,
                          flash: flash),
                      _ShareButton(
                          riverineBand: riverineBand,
                          flashRisk: flashRisk,
                          riverine: riverine,
                          flash: flash),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Two status rows
                  _StatusRow(
                    icon: Icons.water_outlined,
                    label: isUrdu ? 'دریائی سیلاب' : 'Riverine',
                    bandName: riverine?.hasRiverReachData == true
                        ? riverineBand.name(isUrdu)
                        : (isUrdu ? 'ڈیٹا نہیں' : 'No reach data'),
                    color: riverineBand.color,
                    textDir: textDir,
                    isLoading: riverineAsync.isLoading,
                  ),
                  const SizedBox(height: 6),
                  _StatusRow(
                    icon: Icons.thunderstorm_outlined,
                    label: isUrdu ? 'طوفانی سیلاب' : 'Flash flood',
                    bandName: flashRisk.name(isUrdu),
                    color: flashRisk.color,
                    textDir: textDir,
                    isLoading: flashAsync.isLoading,
                  ),
                  const SizedBox(height: 10),

                  // Worst action text
                  _ActionBox(
                    text: flashRisk.index >= FlashFloodRisk.high.index
                        ? flashRisk.action(isUrdu)
                        : riverineBand.action(isUrdu),
                    color: worstColor,
                    textDir: textDir,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String bandName;
  final Color color;
  final TextDirection textDir;
  final bool isLoading;

  const _StatusRow({
    required this.icon,
    required this.label,
    required this.bandName,
    required this.color,
    required this.textDir,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: textDir,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF616161))),
        const SizedBox(width: 8),
        if (isLoading)
          const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5))
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              bandName,
              style: TextStyle(
                  fontSize: 12, color: color, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

class _ActionBox extends StatelessWidget {
  final String text;
  final Color color;
  final TextDirection textDir;

  const _ActionBox(
      {required this.text, required this.color, required this.textDir});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        textDirection: textDir,
        children: [
          Icon(Icons.info_outline, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 13,
                  color: color.withAlpha(230),
                  fontWeight: FontWeight.w500),
              textDirection: textDir,
            ),
          ),
        ],
      ),
    );
  }
}

// ── TTS ───────────────────────────────────────────────────────────────────────

class _TtsButton extends ConsumerWidget {
  final FloodBand riverineBand;
  final FlashFloodRisk flashRisk;
  final RiverineFloodData? riverine;
  final FlashFloodAssessment? flash;

  const _TtsButton({
    required this.riverineBand,
    required this.flashRisk,
    required this.riverine,
    required this.flash,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    final tts = ref.read(ttsServiceProvider);

    return IconButton(
      icon: const Icon(Icons.volume_up_outlined),
      color: HifazatTheme.primary,
      iconSize: 20,
      onPressed: () async {
        // Read the worst risk
        final String text;
        if (flashRisk.index >= FlashFloodRisk.high.index && flash != null) {
          text = flashRisk.ttsUtterance(
            flash!.maxUpstreamPrecip6h,
            isUrdu,
            flash!.location.displayName,
          );
        } else if (riverine != null) {
          text = riverineBand.ttsUtterance(
            riverine!.peakForecastDischarge,
            isUrdu,
            riverine!.location.displayName,
          );
        } else {
          return;
        }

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

// ── Share ─────────────────────────────────────────────────────────────────────

class _ShareButton extends ConsumerWidget {
  final FloodBand riverineBand;
  final FlashFloodRisk flashRisk;
  final RiverineFloodData? riverine;
  final FlashFloodAssessment? flash;

  const _ShareButton({
    required this.riverineBand,
    required this.flashRisk,
    required this.riverine,
    required this.flash,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(languageProvider); // reactive to language changes

    return IconButton(
      icon: const Icon(Icons.share_outlined),
      color: HifazatTheme.primary,
      iconSize: 20,
      onPressed: () {
        final String text;
        if (flashRisk.index >= FlashFloodRisk.high.index && flash != null) {
          text = flashRisk.shareText(
            flash!.maxUpstreamPrecip6h,
            flash!.location.displayName,
          );
        } else if (riverine != null) {
          text = riverineBand.shareText(
            riverine!.peakForecastDischarge,
            riverine!.location.displayName,
          );
        } else {
          return;
        }
        Share.share(text, subject: 'Hifazat Flood Alert');
      },
    );
  }
}
