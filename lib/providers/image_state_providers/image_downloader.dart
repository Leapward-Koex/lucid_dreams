import 'package:lucid_dreams/providers/image_state_providers/image_meta_data_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/local_image_provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'image_list_provider.dart';
import 'package:collection/collection.dart';

final imageDownloaderProvider = Provider((ref) {
  return ImageDownloader(ref);
});

class ImageDownloader {
  final Ref ref;

  ImageDownloader(this.ref);

  Future<void> downloadImages(List<ImageData> images) async {
    final dir = await getApplicationDocumentsDirectory();
    final imageDir = Directory('${dir.path}/images');

    // Ensure the directory exists
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    // Get existing image files
    final existingFiles = imageDir.listSync().whereType<File>().toList();

    // Download new images
    var newImages = <File>[];
    await Future.wait(images.map((imageData) => downloadImage(imageData, imageDir, newImages, existingFiles)));

    // Delete all files that we didn't just download here
    for (final existingFile in existingFiles) {
      if (newImages.firstWhereOrNull((newImage) => newImage.path == existingFile.path) == null) {
        print('Deleting old image ${existingFile.path}');
        await existingFile.delete();
      }
    }

    ref.read(imageMetaDataProvider.notifier).updateMetaData(images);

    // Save the timestamp of the last update
    ref.read(lastUpdateProvider.notifier).state = DateTime.now();
  }

  Future<void> downloadImage(ImageData imageData, Directory imageDir, List<File> newImages, List<File> existingFiles) async {
    final fileName = 'image_${imageData.id}.jpg';
    final filePath = '${imageDir.path}/$fileName';
    final file = File(filePath);
    newImages.add(file);

    // Check if file already exists
    if (existingFiles.firstWhereOrNull((existingFile) => existingFile.path == filePath) != null) {
      print("File $filePath already exists, skipping download");
      return;
    }

    // Download the image
    print('Downloading ${imageData.imageUrl}');
    final response = await http.get(Uri.parse(imageData.imageUrl));
    print('Downloaded ${imageData.imageUrl}');
    if (response.statusCode == 200) {
      await file.writeAsBytes(response.bodyBytes);
      await ref.read(localImagesProvider.notifier).loadImages(); // Imediately update list to ensure image is shown
    }
  }
}

final lastUpdateProvider = StateProvider<DateTime?>((ref) => null);
