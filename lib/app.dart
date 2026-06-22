import 'package:flutter/material.dart';

import 'package:hifazat/core/theme.dart';
import 'package:hifazat/ui/home/home_screen.dart';

class HifazatApp extends StatelessWidget {
  const HifazatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hifazat',
      debugShowCheckedModeBanner: false,
      theme: HifazatTheme.light,
      home: const HomeScreen(),
    );
  }
}
