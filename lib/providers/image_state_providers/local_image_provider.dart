// lib/providers/local_images_notifier.dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucid_dreams/providers/image_state_providers/current_image_index_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_downloader.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_manager_provider.dart';
import 'package:path/path.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:collection/collection.dart';

final localImagesProvider = StateNotifierProvider<LocalImagesNotifier, List<File>>((ref) => LocalImagesNotifier(ref));

class LocalImagesNotifier extends StateNotifier<List<File>> {
  final Ref ref;

  LocalImagesNotifier(this.ref) : super([]) {
    ref.watch(imageManagerProvider);
    loadImages();
  }

  Future<void> loadImages() async {
    final dir = await getApplicationDocumentsDirectory();
    final imageDir = Directory('${dir.path}/images');

    if (await imageDir.exists()) {
      final files = imageDir.listSync().whereType<File>().toList();
      final currentImageIndex = ref.read(currentImageIndexProvider);

      if (state.isNotEmpty) {
        var currentlyShowingImage = state[currentImageIndex];
        files.shuffle();
        var newIndexOfCurrentlyShowingImage = files.indexWhere((file) => file.path == currentlyShowingImage.path);
        if (newIndexOfCurrentlyShowingImage != -1) {
          // If current image is in the new array then swap the location of the current image with the image at the current index so the screensaver doesn't prematurely go to a diffrent iamge
          var newImageAtCurrentlyShowingIndex = files[currentImageIndex];
          files[currentImageIndex] = currentlyShowingImage;
          files[newIndexOfCurrentlyShowingImage] = newImageAtCurrentlyShowingIndex;
        }
      } else {
        files.shuffle();
      }

      if (currentImageIndex >= files.length && files.isNotEmpty) {
        ref.read(currentImageIndexProvider.notifier).state = 0;
      }

      state = files;
    } else {
      state = [];
    }
  }
}

String getImageIdFromFilePath(String filepath) {
  var fileName = basename(filepath);
  var withoutPrefix = fileName.replaceFirst("image_", "");
  var withoutSuffix = withoutPrefix.replaceFirst(".jpg", "");
  return withoutSuffix;
}
