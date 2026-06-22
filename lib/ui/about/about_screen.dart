import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/domain/providers.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    ref.watch(stringsProvider); // kept for reactive rebuilds on language change
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isUrdu ? 'بارے میں | معلومات' : 'About & Data Sources',
          textDirection: textDir,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── App identity ─────────────────────────────────────────────────
          _Section(
            child: Column(
              children: [
                const Icon(Icons.shield, color: HifazatTheme.primary, size: 52),
                const SizedBox(height: 8),
                const Text('حفاظت | Hifazat',
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  isUrdu
                      ? 'پاکستان کی آب و ہوا سے حفاظت'
                      : 'Pakistan Multi-Hazard Climate Safety',
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFF616161)),
                ),
                const SizedBox(height: 4),
                const Text('Version 1.0.0',
                    style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── DISCLAIMER — prominent, always bilingual ──────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFF9800), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '⚠️ IMPORTANT DISCLAIMER',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFFBF360C)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'This app provides hazard estimates based on third-party forecast models. '
                  'It is NOT a substitute for official warnings from Pakistan Meteorological '
                  'Department (PMD) and the National / Provincial Disaster Management Authorities '
                  '(NDMA / PDMA). In any emergency, always follow official advisories.',
                  style: TextStyle(fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 10),
                const Text(
                  '⚠️ اہم اعلان',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFFBF360C)),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 6),
                const Text(
                  'یہ ایپ تیسرے فریق کے پیش گوئی ماڈلز پر مبنی ہے اور PMD اور NDMA/PDMA کے سرکاری انتباہات کا متبادل نہیں۔ ہنگامی صورت میں ہمیشہ سرکاری ہدایات پر عمل کریں۔',
                  style: TextStyle(fontSize: 13, height: 1.5),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Official resources ────────────────────────────────────────────
          _Section(
            title: isUrdu ? 'سرکاری ذرائع' : 'Official Resources',
            textDir: textDir,
            child: Column(
              children: [
                _ResourceTile(
                  icon: Icons.cloud,
                  title: isUrdu
                      ? 'پاکستان محکمہ موسمیات (PMD)'
                      : 'Pakistan Meteorological Department (PMD)',
                  subtitle: 'pmd.gov.pk',
                  url: 'https://www.pmd.gov.pk',
                  textDir: textDir,
                ),
                const Divider(height: 1, indent: 56),
                _ResourceTile(
                  icon: Icons.emergency,
                  title: isUrdu
                      ? 'قومی آفت انتظامیہ (NDMA)'
                      : 'National Disaster Management Authority (NDMA)',
                  subtitle: 'ndma.gov.pk — Helpline: 1700',
                  url: 'https://ndma.gov.pk',
                  textDir: textDir,
                ),
                const Divider(height: 1, indent: 56),
                _ResourceTile(
                  icon: Icons.phone_in_talk,
                  title: isUrdu ? 'ریسکیو (1122)' : 'Rescue Services (1122)',
                  subtitle: isUrdu
                      ? 'زیادہ تر صوبوں میں ہنگامی ریسکیو'
                      : 'Emergency rescue in most provinces',
                  textDir: textDir,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── Data sources ──────────────────────────────────────────────────
          _Section(
            title: isUrdu ? 'ڈیٹا کے ذرائع' : 'Data Sources',
            textDir: textDir,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ResourceTile(
                  icon: Icons.public,
                  title: 'Open-Meteo',
                  subtitle: isUrdu
                      ? 'موسم، فضائی معیار، سیلاب — CC BY 4.0'
                      : 'Weather, Air Quality, Flood — CC BY 4.0',
                  url: 'https://open-meteo.com',
                  textDir: textDir,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    isUrdu
                        ? 'Open-Meteo کا ڈیٹا Creative Commons Attribution 4.0 (CC BY 4.0) لائسنس کے تحت استعمال کیا گیا ہے۔'
                        : 'Open-Meteo data is used under the Creative Commons Attribution 4.0 International licence (CC BY 4.0).',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF9E9E9E)),
                    textDirection: textDir,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── How hazard levels work ────────────────────────────────────────
          _Section(
            title: isUrdu ? 'خطرے کی سطحیں' : 'How Hazard Levels Work',
            textDir: textDir,
            child: Text(
              isUrdu
                  ? 'ہر خطرے کی سطح خودکار طور پر حساب کی جاتی ہے۔ ڈیٹا ہر 30-60 منٹ میں اپ ڈیٹ ہوتا ہے۔ آف لائن ہونے پر آخری ڈیٹا دکھایا جاتا ہے۔'
                  : 'Each hazard level is computed locally from forecast data using published thresholds (US AQI standard for air quality; heat-index scale for heat; GloFAS for riverine flood). Data refreshes every 30–60 minutes. The last-fetched values are shown when offline.',
              style: const TextStyle(fontSize: 13, height: 1.5),
              textDirection: textDir,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String? title;
  final TextDirection textDir;
  final Widget child;

  const _Section({this.title, this.textDir = TextDirection.ltr, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: HifazatTheme.primary),
                textDirection: textDir,
              ),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class _ResourceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? url;
  final TextDirection textDir;

  const _ResourceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.url,
    required this.textDir,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      leading: Icon(icon, color: HifazatTheme.primary),
      title: Text(title, textDirection: textDir,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, textDirection: textDir,
          style: const TextStyle(fontSize: 12)),
      trailing: url != null
          ? const Icon(Icons.open_in_new, size: 16, color: Colors.grey)
          : null,
      onTap: url != null
          ? () => launchUrl(Uri.parse(url!),
              mode: LaunchMode.externalApplication)
          : null,
    );
  }
}
