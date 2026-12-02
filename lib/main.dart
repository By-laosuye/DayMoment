import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'app.dart';
import 'data/models/day_event.dart';
import 'data/settings/settings_store.dart';
import 'providers/event_providers.dart';
import 'providers/settings_providers.dart';
import 'services/notification_service.dart';
import 'shared/widgets/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();

  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open([DayEventSchema], directory: dir.path);
  final prefs = await SharedPreferences.getInstance();
  final store = SettingsStore(prefs);

  await NotificationService.instance.init();

  runApp(ProviderScope(
    overrides: [
      isarProvider.overrideWithValue(isar),
      settingsStoreProvider.overrideWithValue(store),
    ],
    child: const SplashScreen(child: DayMomentApp()),
  ));
}
