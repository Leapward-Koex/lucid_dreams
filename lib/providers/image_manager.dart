import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'image_downloader.dart';
import 'image_provider.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

final imageManagerProvider = FutureProvider<void>((ref) async {
  final lastUpdate = ref.watch(lastUpdateProvider);
  final now = DateTime.now();

  if (lastUpdate == null || now.difference(lastUpdate).inHours >= 24) {
    // Time to redownload images
    final imageList = await ref.read(imageListProvider.future);
    await ref.read(imageDownloaderProvider).downloadImages(imageList);
  } else {
    // Ensure images are available
    final dir = await getApplicationDocumentsDirectory();
    final imageDir = Directory('${dir.path}/images');
    if (!await imageDir.exists() || imageDir.listSync().isEmpty) {
      final imageList = await ref.read(imageListProvider.future);
      await ref.read(imageDownloaderProvider).downloadImages(imageList);
    }
  }
});

final localImagesProvider = FutureProvider<List<File>>((ref) async {
  await ref.watch(imageManagerProvider.future);

  final dir = await getApplicationDocumentsDirectory();
  final imageDir = Directory('${dir.path}/images');

  if (await imageDir.exists()) {
    final files = imageDir
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.jpg'))
        .toList();
    files.sort((a, b) => a.path.compareTo(b.path)); // Sort files by name
    return files;
  } else {
    return [];
  }
});
