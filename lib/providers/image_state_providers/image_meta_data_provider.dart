// lib/providers/local_images_notifier.dart
import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucid_dreams/providers/image_state_providers/current_image_index_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_list_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/local_image_provider.dart';
import 'package:lucid_dreams/settings_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

final imageMetaDataProvider = StateNotifierProvider<ImageMetaDataNotifier, Map<String, ImageData>>((ref) => ImageMetaDataNotifier(ref));

class ImageMetaDataNotifier extends StateNotifier<Map<String, ImageData>> {
  final Ref ref;

  ImageMetaDataNotifier(this.ref) : super({}) {
    _loadMetaDataFromDisk();
  }

  Future<void> _loadMetaDataFromDisk() async {
    final prefs = await SharedPreferences.getInstance();

    // Load the selected API provider
    final imageDataString = prefs.getString(SettingsKeys.imageDataMeta) ?? "[]";
    final dataList = json.decode(imageDataString);
    List<ImageData> imageData = List<ImageData>.from(dataList.map((data) => ImageData.fromJson(data)));
    state = imageData.fold({}, (map, obj) {
      map[obj.id] = obj;
      return map;
    });
  }

  Future<void> updateMetaData(List<ImageData> imageData) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(SettingsKeys.imageDataMeta, json.encode(imageData));
    state = imageData.fold({}, (map, obj) {
      map[obj.id] = obj;
      return map;
    });
  }
}

final currentImageMetaDataProvider =
    StateNotifierProvider<CurrentImageMetaDataNotifier, ImageData?>((ref) => CurrentImageMetaDataNotifier(ref));

class CurrentImageMetaDataNotifier extends StateNotifier<ImageData?> {
  final Ref ref;
  CurrentImageMetaDataNotifier(this.ref) : super(null) {
    var currentImageIndex = ref.watch(currentImageIndexProvider);
    var localImages = ref.watch(localImagesProvider);
    var localImageData = ref.watch(imageMetaDataProvider);

    if (localImages.length > currentImageIndex) {
      var currentImage = localImages[currentImageIndex];
      state = localImageData[getImageIdFromFilePath(currentImage.path)];
    }
  }
}
