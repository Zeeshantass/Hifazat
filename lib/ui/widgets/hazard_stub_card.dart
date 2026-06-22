import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hifazat/core/strings.dart';
import 'package:hifazat/core/theme.dart';
import 'package:hifazat/domain/providers.dart';

class HazardStubCard extends ConsumerWidget {
  final IconData icon;
  final String Function(AppStrings) nameGetter;

  const HazardStubCard({
    super.key,
    required this.icon,
    required this.nameGetter,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final textDir = s.isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Card(
      color: HifazatTheme.stubBackground,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          textDirection: textDir,
          children: [
            Icon(icon, size: 24, color: HifazatTheme.stubForeground),
            const SizedBox(width: 12),
            Text(
              nameGetter(s),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: HifazatTheme.stubForeground,
              ),
              textDirection: textDir,
            ),
            const Spacer(),
            Text(
              s.comingSoon,
              style: const TextStyle(
                fontSize: 12,
                color: HifazatTheme.stubForeground,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.lock_outline,
                size: 14, color: HifazatTheme.stubForeground),
          ],
        ),
      ),
    );
  }
}
