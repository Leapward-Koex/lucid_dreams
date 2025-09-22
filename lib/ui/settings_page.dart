import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucid_dreams/providers/api_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_downloader.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_list_provider.dart';
import 'package:lucid_dreams/settings_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import your providers
import 'package:lucid_dreams/providers/settings_providers/search_term_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/ken_burns_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/image_duration_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/api_specific_settings_providers/pixabay_image_type_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_manager_provider.dart';

class SettingsPage extends HookConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = useMemoized(() => SharedPreferences.getInstance(), []);
    final asyncPrefs = useFuture(prefs);

    // Check if SharedPreferences are loaded
    if (!asyncPrefs.hasData) {
      return Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final sharedPrefs = asyncPrefs.data!;

    // Common settings
    final searchTerm = ref.watch(searchTermProvider);
    final controller = useTextEditingController(text: searchTerm);
    final kenBurnsEnabled = ref.watch(kenBurnsProvider);
    final imageDuration = ref.watch(imageDurationProvider);
    final localImageDuration = useState(imageDuration);

    // API provider selection
    final apiProviderType = ref.watch(apiProviderTypeProvider);
    var localApiProviderType = useState(apiProviderType);

    // Provider-specific settings
    // Pixabay
    final pixabayImageType = ref.watch(pixabayImageTypeProvider);
    var localPixabayImageType = useState(pixabayImageType);

    // Unsplash
    // final unsplashOrientation = ref.watch(unsplashOrientationProvider);
    // final unsplashColor = ref.watch(unsplashColorProvider);

    // Pexels
    // final pexelsOrientation = ref.watch(pexelsOrientationProvider);
    // final pexelsSize = ref.watch(pexelsSizeProvider);

    // Dropdown options
    final apiProviderOptions = {
      ApiProviderType.pixabay: 'Pixabay',
      ApiProviderType.unsplash: 'Unsplash',
      // ApiProviderType.picre: 'Pic.Re'
    };

    // List of duration options
    final durationOptions = {
      10: '10 seconds',
      30: '30 seconds',
      120: '2 minutes',
      300: '5 minutes',
      600: '10 minutes',
    };

    // List of image type options
    final imageTypeOptions = {
      'all': 'All',
      'photo': 'Photo',
      'illustration': 'Illustration',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // API Provider Dropdown
          DropdownButtonFormField<ApiProviderType>(
            value: apiProviderType,
            decoration: const InputDecoration(labelText: 'Image Provider'),
            items: apiProviderOptions.entries
                .map(
                  (entry) => DropdownMenuItem<ApiProviderType>(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                localApiProviderType.value = value;
              }
            },
          ),
          const SizedBox(height: 20),
          // Common settings (Search Term, Ken Burns, Image Duration)
          // ... [As previously implemented]
          // Provider-specific settings
          if (localApiProviderType.value == ApiProviderType.pixabay) ...[
            // Pixabay-specific settings
            DropdownButtonFormField<String>(
              value: pixabayImageType,
              decoration: const InputDecoration(labelText: 'Image Type'),
              items: imageTypeOptions.entries
                  .map(
                    (entry) => DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  localPixabayImageType.value = value;
                }
              },
            )
            // Safe Search Switch
          ],
          if (localApiProviderType.value == ApiProviderType.unsplash) ...[
            // Unsplash-specific settings
            // Orientation Dropdown
            // Color Dropdown
          ],
          // if (localApiProviderType.value != ApiProviderType.picre) ...[
          //   const SizedBox(height: 20),
          //   TextField(
          //     controller: controller,
          //     decoration: const InputDecoration(labelText: 'Search Term'),
          //   ),
          // ],
          DropdownButtonFormField<int>(
            value: imageDuration,
            decoration: const InputDecoration(labelText: 'Image Duration'),
            items: durationOptions.entries
                .map(
                  (entry) => DropdownMenuItem<int>(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                localImageDuration.value = value;
              }
            },
          ),

          const SizedBox(height: 20),
          const SizedBox(height: 20),
          SwitchListTile(
            title: const Text('Enable Ken Burns Effect'),
            value: kenBurnsEnabled,
            onChanged: (value) {
              ref.read(kenBurnsProvider.notifier).state = value;
              sharedPrefs.setBool(SettingsKeys.kenBurnsEnabled, value);
            },
          ),
          const SizedBox(height: 20),
          // Save Button
          ElevatedButton(
            onPressed: () {
              // Save common settings
              ref.read(apiProviderTypeProvider.notifier).state =
                  localApiProviderType.value;
              sharedPrefs.setInt(SettingsKeys.apiProviderType,
                  localApiProviderType.value.index);
              ref.read(searchTermProvider.notifier).state = controller.text;
              sharedPrefs.setString(SettingsKeys.searchTerm, controller.text);
              ref.read(imageDurationProvider.notifier).state =
                  localImageDuration.value;
              sharedPrefs.setInt(
                  SettingsKeys.imageDuration, localImageDuration.value);

              // Save pixabay settings
              ref.read(pixabayImageTypeProvider.notifier).state =
                  localPixabayImageType.value;
              sharedPrefs.setString(
                  SettingsKeys.pixabayImageType, localPixabayImageType.value);

              ref.invalidate(imageListProvider);
              ref.invalidate(lastUpdateProvider);

              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
