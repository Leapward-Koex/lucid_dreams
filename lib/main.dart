import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucid_dreams/ui/screensaver_page.dart';
import 'package:lucid_dreams/ui/settings_page.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Screensaver App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: ScreensaverPage(),
        routes: {
          '/settings': (context) => SettingsPage(),
        });
  }
}
