import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hifazat/app.dart';
import 'package:hifazat/data/models/pinned_location.dart';
import 'package:hifazat/domain/background_poller.dart';
import 'package:hifazat/domain/providers.dart';
import 'package:hifazat/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  // Restore persisted location
  PinnedLocation? savedLocation;
  final savedJson = prefs.getString('pinned_location');
  if (savedJson != null) {
    try {
      savedLocation = PinnedLocation.fromJsonString(savedJson);
    } catch (_) {}
  }

  // Restore language preference (default: Urdu)
  final savedIsUrdu = prefs.getBool('is_urdu') ?? true;

  // Initialize local notifications and request permission
  await NotificationService.initialize();
  await NotificationService.requestPermission();

  // Register 30-minute background hazard poll
  await registerBackgroundPoll();

  runApp(
    ProviderScope(
      overrides: [
        pinnedLocationProvider.overrideWith(
          (ref) => PinnedLocationNotifier(savedLocation),
        ),
        languageProvider.overrideWith(
          (ref) => LanguageNotifier(savedIsUrdu),
        ),
      ],
      child: const HifazatApp(),
    ),
  );
}
