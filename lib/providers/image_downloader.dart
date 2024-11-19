import 'package:path_provider/path_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'image_provider.dart';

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

    // Create a set of image IDs from the new list
    final newImageIds = images.map((img) => img.id).toSet();

    // Delete images that are not in the new list
    for (final file in existingFiles) {
      final fileName = file.uri.pathSegments.last;
      final idMatch = RegExp(r'image_(\d+)\.jpg').firstMatch(fileName);
      if (idMatch != null) {
        final id = int.tryParse(idMatch.group(1)!);
        if (id != null && !newImageIds.contains(id)) {
          await file.delete();
        }
      }
    }

    // Download new images
    for (var imageData in images) {
      final fileName = 'image_${imageData.id}.jpg';
      final filePath = '${imageDir.path}/$fileName';
      final file = File(filePath);

      // Check if file already exists
      if (await file.exists()) {
        continue; // Skip downloading
      }

      // Download the image
      final response = await http.get(Uri.parse(imageData.largeImageURL));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
      }
    }

    // Save the timestamp of the last update
    ref.read(lastUpdateProvider.notifier).state = DateTime.now();
  }
}

final lastUpdateProvider = StateProvider<DateTime?>((ref) => null);
