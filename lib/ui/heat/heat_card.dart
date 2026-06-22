import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/data/models/weather_data.dart';
import 'package:hifazat/domain/heat_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/heat/heat_band_color.dart';
import 'package:hifazat/ui/heat/heat_detail_screen.dart';

class HeatCard extends ConsumerWidget {
  const HeatCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return weatherAsync.when(
      loading: () => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.device_thermostat,
                  size: 28, color: HifazatTheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(s.heat)),
              const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
        ),
      ),
      error: (e, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.cloud_off_outlined, color: Colors.red),
                const SizedBox(width: 8),
                Text(s.heat,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 4),
              Text(s.networkError,
                  style: const TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(weatherProvider),
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(s.retry),
              ),
            ],
          ),
        ),
      ),
      data: (data) {
        if (data == null) return const SizedBox.shrink();
        return _HeatCardContent(data: data);
      },
    );
  }
}

class _HeatCardContent extends ConsumerWidget {
  final WeatherData data;
  const _HeatCardContent({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isUrdu = ref.watch(languageProvider);
    final band = heatBandFor(data.apparentTemperatureCelsius);
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HeatDetailScreen(data: data)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 6, color: band.color),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      const Icon(Icons.device_thermostat,
                          color: HifazatTheme.primary, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.heat,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: HifazatTheme.primary,
                          ),
                          textDirection: textDir,
                        ),
                      ),
                      _TtsButton(data: data, band: band),
                      _ShareButton(data: data, band: band),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Temperature + band
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${data.apparentTemperatureCelsius.round()}°C',
                        style: TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w200,
                          color: band.color,
                          height: 1,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu ? 'گرمی کا احساس' : 'Heat index',
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey[600]),
                              textDirection: textDir,
                            ),
                            Text(
                              band.name(isUrdu),
                              style: TextStyle(
                                fontSize: 14,
                                color: band.color,
                                fontWeight: FontWeight.w700,
                              ),
                              textDirection: textDir,
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Action
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: band.color.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      textDirection: textDir,
                      children: [
                        Icon(Icons.info_outline, size: 16, color: band.color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            band.action(isUrdu),
                            style: TextStyle(
                              fontSize: 13,
                              color: band.color.withAlpha(230),
                              fontWeight: FontWeight.w500,
                            ),
                            textDirection: textDir,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.updatedAt(
                      '${data.fetchedAt.hour.toString().padLeft(2, '0')}:${data.fetchedAt.minute.toString().padLeft(2, '0')}',
                    ),
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9E9E9E)),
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

// ── TTS button ────────────────────────────────────────────────────────────────

class _TtsButton extends ConsumerWidget {
  final WeatherData data;
  final HeatBand band;
  const _TtsButton({required this.data, required this.band});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    final tts = ref.read(ttsServiceProvider);
    return IconButton(
      icon: const Icon(Icons.volume_up_outlined),
      color: HifazatTheme.primary,
      iconSize: 20,
      tooltip: isUrdu ? 'آواز سنیں' : 'Read aloud',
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

// ── Share button ──────────────────────────────────────────────────────────────

class _ShareButton extends ConsumerWidget {
  final WeatherData data;
  final HeatBand band;
  const _ShareButton({required this.data, required this.band});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    return IconButton(
      icon: const Icon(Icons.share_outlined),
      color: HifazatTheme.primary,
      iconSize: 20,
      tooltip: isUrdu ? 'شیئر کریں' : 'Share',
      onPressed: () => Share.share(
        band.shareText(data.apparentTemperatureCelsius, data.location.displayName),
        subject: 'Hifazat Heat Alert',
      ),
    );
  }
}
