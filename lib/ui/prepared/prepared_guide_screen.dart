import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/ui/prepared/prepared_guide_content.dart';

class PreparedGuideScreen extends ConsumerWidget {
  const PreparedGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(languageProvider);
    ref.watch(stringsProvider); // reactive to language change
    final textDir = isUrdu ? TextDirection.rtl : TextDirection.ltr;
    final sections = PreparedGuideContent.all();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isUrdu ? 'بچاؤ کی تیاری' : 'Be Prepared',
          textDirection: textDir,
        ),
        backgroundColor: HifazatTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: sections.length,
        itemBuilder: (context, i) =>
            _SectionCard(section: sections[i], isUrdu: isUrdu, textDir: textDir),
      ),
    );
  }
}

class _SectionCard extends StatefulWidget {
  final GuideSection section;
  final bool isUrdu;
  final TextDirection textDir;
  const _SectionCard({
    required this.section,
    required this.isUrdu,
    required this.textDir,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final sec = widget.section;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header — tap to expand
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                textDirection: widget.textDir,
                children: [
                  Icon(sec.icon, color: HifazatTheme.primary, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.isUrdu ? sec.titleUr : sec.titleEn,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: HifazatTheme.primary,
                      ),
                      textDirection: widget.textDir,
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          // Items
          if (_expanded) ...[
            const Divider(height: 1),
            ...sec.items.map(
              (item) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                child: Row(
                  textDirection: widget.textDir,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(
                            fontSize: 16, color: HifazatTheme.primary)),
                    Expanded(
                      child: Text(
                        widget.isUrdu ? item.ur : item.en,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                        textDirection: widget.textDir,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
