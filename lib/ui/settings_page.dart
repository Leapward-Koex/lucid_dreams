import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lucid_dreams/providers/image_manager.dart';
import 'package:lucid_dreams/providers/ken_burns_provider.dart';
import 'package:lucid_dreams/providers/search_term_provider.dart';

class SettingsPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchTerm = ref.watch(searchTermProvider);
    final controller = useTextEditingController(text: searchTerm);
    final kenBurnsEnabled = ref.watch(kenBurnsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: controller,
              decoration: InputDecoration(labelText: 'Search Term'),
            ),
            SizedBox(height: 20),
            SwitchListTile(
              title: Text('Enable Ken Burns Effect'),
              value: kenBurnsEnabled,
              onChanged: (value) {
                ref.read(kenBurnsProvider.notifier).state = value;
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ref.read(searchTermProvider.notifier).state = controller.text;
                // Trigger image redownload
                ref.invalidate(imageManagerProvider);
                Navigator.pop(context);
              },
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
