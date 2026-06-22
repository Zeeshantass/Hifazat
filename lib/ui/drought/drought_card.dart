import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hifazat/core/strings.dart';
import 'package:hifazat/core/theme.dart';
import 'package:hifazat/data/models/drought_data.dart';
import 'package:hifazat/domain/drought_thresholds.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/services/hazard_cache.dart';

class DroughtCard extends ConsumerWidget {
  const DroughtCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isUrdu = ref.watch(languageProvider);
    final async = ref.watch(droughtProvider);
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return async.when(
      loading: () => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.water_drop_outlined,
                  size: 28, color: HifazatTheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(s.drought)),
              const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
        ),
      ),
      error: (e, st) => const SizedBox.shrink(),
      data: (data) {
        if (data == null) return const SizedBox.shrink();
        return _DroughtContent(data: data, isUrdu: isUrdu, textDir: textDir, s: s);
      },
    );
  }
}

class _DroughtContent extends StatelessWidget {
  final DroughtData data;
  final bool isUrdu;
  final TextDirection textDir;
  final AppStrings s;

  const _DroughtContent({
    required this.data,
    required this.isUrdu,
    required this.textDir,
    required this.s,
  });

  Color get _levelColor => switch (data.level) {
        DroughtLevel.surplus => const Color(0xFF1565C0),
        DroughtLevel.normal => const Color(0xFF4CAF50),
        DroughtLevel.mild => const Color(0xFFFFC107),
        DroughtLevel.moderate => const Color(0xFFFF9800),
        DroughtLevel.severe => const Color(0xFFE53935),
      };

  @override
  Widget build(BuildContext context) {
    final stale = isStale(data.fetchedAt);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 4, color: _levelColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.water_drop_outlined,
                        color: HifazatTheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.drought,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: HifazatTheme.primary,
                        ),
                        textDirection: textDir,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _levelColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        data.level.name(isUrdu),
                        style: TextStyle(
                          fontSize: 12,
                          color: _levelColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  data.level.body(isUrdu),
                  style: const TextStyle(fontSize: 13, color: Color(0xFF424242)),
                  textDirection: textDir,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Metric(
                      label: isUrdu ? '30 دن کی بارش' : 'Last 30 days',
                      value: '${data.recentPrecipMm.round()} mm',
                    ),
                    _Metric(
                      label: isUrdu ? 'موسمی معیار' : 'Seasonal norm',
                      value: '${data.baselineMm.round()} mm',
                    ),
                    _Metric(
                      label: isUrdu ? 'اگلے 7 دن' : 'Forecast 7d',
                      value: '${data.forecastPrecipMm.round()} mm',
                    ),
                  ],
                ),
                if (stale)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      s.updatedAt(_hhmm(data.fetchedAt)),
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFFFF9800)),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    isUrdu
                        ? 'صرف معلوماتی — کوئی انتباہ نہیں'
                        : 'Info only — no push alert for drought',
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF9E9E9E)),
                    textDirection: textDir,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _hhmm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF9E9E9E))),
      ],
    );
  }
}
