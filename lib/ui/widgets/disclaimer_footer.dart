import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hifazat/domain/providers.dart';

/// Mandatory disclaimer — Rule 1.
/// Must appear on every screen that shows hazard data.
class DisclaimerFooter extends ConsumerWidget {
  const DisclaimerFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final textDir = s.isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFF9800)),
      ),
      child: Column(
        crossAxisAlignment: s.isUrdu
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            s.disclaimerLine1,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: Color(0xFFBF360C),
            ),
            textDirection: textDir,
          ),
          const SizedBox(height: 6),
          _UrlRow(label: s.pmdLabel, url: 'https://www.pmd.gov.pk'),
          const SizedBox(height: 2),
          _UrlRow(label: s.ndmaLabel, url: 'https://ndma.gov.pk'),
          const SizedBox(height: 6),
          Text(
            '${s.dataFrom} ${s.openMeteoAttribution}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF757575)),
            textDirection: textDir,
          ),
        ],
      ),
    );
  }
}

class _UrlRow extends StatelessWidget {
  final String label;
  final String url;
  const _UrlRow({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      ),
      child: Text(
        '$label: $url',
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF1565C0),
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
