import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucid_dreams/animated_screensaver_wrapper.dart';
import 'package:lucid_dreams/providers/api_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/image_duration_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/api_specific_settings_providers/pixabay_image_type_provider.dart';
import 'package:lucid_dreams/settings_keys.dart';
import 'package:lucid_dreams/ui/screensaver_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:lucid_dreams/ui/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucid_dreams/providers/settings_providers/search_term_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/ken_burns_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load the .env file
  await dotenv.load(fileName: ".env");

  // Load SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Load the selected API provider
  final apiProviderTypeIndex = prefs.getInt(SettingsKeys.apiProviderType) ?? 0;
  final apiProviderType =
      ApiProviderType.values.length - 1 >= apiProviderTypeIndex ? ApiProviderType.values[apiProviderTypeIndex] : ApiProviderType.unsplash;

  runApp(
    ProviderScope(
        overrides: [
          searchTermProvider.overrideWith((_) => prefs.getString(SettingsKeys.searchTerm) ?? 'Mountains'),
          kenBurnsProvider.overrideWith((_) => prefs.getBool(SettingsKeys.kenBurnsEnabled) ?? false),
          imageDurationProvider.overrideWith((_) => prefs.getInt(SettingsKeys.imageDuration) ?? 120),
          pixabayImageTypeProvider.overrideWith((_) => prefs.getString(SettingsKeys.pixabayImageType) ?? 'all'),
          apiProviderTypeProvider.overrideWith((_) => apiProviderType),
        ],
        child: MaterialApp(
            title: 'Screensaver App',
            theme: ThemeData(
              primarySwatch: Colors.blue,
            ),
            home: const AnimatedScreensaverWrapper(
              child: ScreensaverPage(),
            ),
            routes: {
              '/settings': (context) => const SettingsPage(),
            })),
  );
}
