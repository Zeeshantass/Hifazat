import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/data/models/air_quality_data.dart';
import 'package:hifazat/domain/aqi_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/air_quality/aqi_band_color.dart';
import 'package:hifazat/ui/air_quality/air_quality_detail_screen.dart';

class AirQualityCard extends ConsumerWidget {
  const AirQualityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final aqAsync = ref.watch(airQualityProvider);

    return aqAsync.when(
      loading: () => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.air, size: 28, color: HifazatTheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(s.loading)),
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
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
              Row(
                children: [
                  const Icon(Icons.cloud_off_outlined, color: Colors.red),
                  const SizedBox(width: 8),
                  Text(s.airQuality,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              Text(s.networkError,
                  style: const TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(airQualityProvider),
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(s.retry),
              ),
            ],
          ),
        ),
      ),
      data: (data) {
        if (data == null) return const SizedBox.shrink();
        return _AqiCardContent(data: data);
      },
    );
  }
}

class _AqiCardContent extends ConsumerWidget {
  final AirQualityData data;
  const _AqiCardContent({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isUrdu = ref.watch(languageProvider);
    final band = aqiBandFor(data.currentAqi);
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AirQualityDetailScreen(data: data),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Coloured status bar
            Container(
              height: 6,
              color: band.color,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      const Icon(Icons.air,
                          color: HifazatTheme.primary, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.airQuality,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: HifazatTheme.primary,
                          ),
                          textDirection: textDir,
                        ),
                      ),
                      // TTS button
                      _TtsIconButton(data: data, band: band),
                      // Share button
                      _ShareIconButton(data: data, band: band),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // AQI number + band name
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${data.currentAqi}',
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
                              'AQI',
                              style: TextStyle(
                                fontSize: 13,
                                color: band.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              band.name(isUrdu),
                              style: TextStyle(
                                fontSize: 13,
                                color: band.color,
                                fontWeight: FontWeight.w600,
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
                  // Action line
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
                  // PM2.5 + updated timestamp
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'PM2.5: ${data.currentPm25.toStringAsFixed(1)} µg/m³',
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF9E9E9E)),
                      ),
                      Text(
                        s.updatedAt(_hhmm(data.fetchedAt)),
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF9E9E9E)),
                      ),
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

  String _hhmm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

// ── TTS icon button ───────────────────────────────────────────────────────────

class _TtsIconButton extends ConsumerWidget {
  final AirQualityData data;
  final AqiBand band;
  const _TtsIconButton({required this.data, required this.band});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    final tts = ref.read(ttsServiceProvider);

    return IconButton(
      icon: const Icon(Icons.volume_up_outlined),
      tooltip: isUrdu ? 'آواز سنیں' : 'Read aloud',
      color: HifazatTheme.primary,
      iconSize: 20,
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

// ── Share icon button ─────────────────────────────────────────────────────────

class _ShareIconButton extends ConsumerWidget {
  final AirQualityData data;
  final AqiBand band;
  const _ShareIconButton({required this.data, required this.band});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    return IconButton(
      icon: const Icon(Icons.share_outlined),
      tooltip: isUrdu ? 'شیئر کریں' : 'Share',
      color: HifazatTheme.primary,
      iconSize: 20,
      onPressed: () {
        final text = band.shareText(
          data.currentAqi,
          data.currentPm25,
          data.location.displayName,
        );
        Share.share(text, subject: 'Hifazat Air Quality Alert');
      },
    );
  }
}
