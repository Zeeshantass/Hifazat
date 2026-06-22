import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/data/models/weather_data.dart';
import 'package:hifazat/domain/providers.dart';

class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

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
              const Icon(Icons.thermostat_outlined,
                  size: 28, color: HifazatTheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(s.loading,
                    style: const TextStyle(color: HifazatTheme.primary)),
              ),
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
                  Text(s.errorLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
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
        return _WeatherContent(data: data);
      },
    );
  }
}

class _WeatherContent extends ConsumerWidget {
  final WeatherData data;
  const _WeatherContent({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final textDir = s.isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment:
              s.isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                const Icon(Icons.thermostat,
                    color: HifazatTheme.primary, size: 24),
                const SizedBox(width: 8),
                Text(
                  s.weather,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: HifazatTheme.primary,
                  ),
                  textDirection: textDir,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Large temperature
            Center(
              child: Text(
                s.tempC(data.temperatureCelsius),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w200,
                  color: HifazatTheme.primary,
                  letterSpacing: -2,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(height: 6),
            // Feels like
            Center(
              child: Text(
                s.feelsLikeStr(data.apparentTemperatureCelsius),
                style: const TextStyle(fontSize: 14, color: Color(0xFF616161)),
                textDirection: textDir,
              ),
            ),
            const Divider(height: 24),
            // Footer: timestamp + attribution
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.updatedAt(_hhmm(data.measurementTime)),
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9E9E9E)),
                ),
                const Text(
                  'Open-Meteo',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _hhmm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
