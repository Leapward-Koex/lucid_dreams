import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'image_downloader.dart';
import 'image_list_provider.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

final imageManagerProvider = FutureProvider<void>((ref) async {
  final lastUpdate = ref.watch(lastUpdateProvider);
  final now = DateTime.now();
  final dir = await getApplicationDocumentsDirectory();
  final imageDir = Directory('${dir.path}/images');

  if (lastUpdate == null || now.difference(lastUpdate).inHours >= 24 || !await imageDir.exists() || imageDir.listSync().isEmpty) {
    print('Image manager: Going to get new image list before downloading');
    // Time to redownload images
    final imageList = await ref.watch(imageListProvider.future);
    await ref.read(imageDownloaderProvider).downloadImages(imageList);
  } else {
    print('Image manager: Not going to update list, not enough time passed');
  }
});
