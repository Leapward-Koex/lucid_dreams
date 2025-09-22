import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart';
import 'package:lucid_dreams/providers/api_provider.dart';
import 'package:collection/collection.dart';

import 'package:lucid_dreams/providers/settings_providers/search_term_provider.dart';
import 'package:lucid_dreams/providers/settings_providers/api_specific_settings_providers/pixabay_image_type_provider.dart';

final imageListProvider = FutureProvider<List<ImageData>>((ref) async {
  final apiProviderType = ref.watch(apiProviderTypeProvider);
  final searchTerm = ref.watch(searchTermProvider);
  print("Going to load image list");
  switch (apiProviderType) {
    case ApiProviderType.pixabay:
      return fetchPixabayImages(ref, searchTerm);
    case ApiProviderType.unsplash:
      return fetchUnsplashImages(ref, searchTerm);
    // case ApiProviderType.picre:
    //   return fetchPicReImages(ref);
    default:
      throw Exception('Unknown API Provider');
  }
});

// Fetch functions for each provider
Future<List<ImageData>> fetchPixabayImages(Ref ref, String searchTerm) async {
  final apiKey = dotenv.env['PIXABAY_API_KEY'];
  if (apiKey == null || apiKey.isEmpty) {
    throw Exception('Pixabay API Key not found in .env file');
  }

  final imageType = ref.watch(pixabayImageTypeProvider);

  print("Going to load image list from pixabay");
  final response = await http.get(Uri.parse(
    'https://pixabay.com/api/?key=$apiKey&q=${Uri.encodeComponent(searchTerm)}'
    '&image_type=$imageType&safesearch=true&orientation=horizontal&per_page=3&',
  ));

  if (response.statusCode == 200) {
    print("Loaded image list from pixabay");

    final data = json.decode(response.body);
    final List hits = data['hits'];

    // As we cannot filter AI generated images via the API, we proceed without that filter
    final images = hits.map((hit) => ImageData.fromPixabayJson(hit)).toList();

    return images;
  } else {
    throw Exception('Failed to load images from pixabay');
  }
}

Future<List<ImageData>> fetchUnsplashImages(Ref ref, String searchTerm) async {
  // Fetch Unsplash images using Unsplash-specific settings
  final apiKey = dotenv.env['UNSPLASH_ACCESS_KEY'];
  if (apiKey == null || apiKey.isEmpty) {
    throw Exception('Unsplash API Key not found in .env file');
  }

  final uri = Uri.https('api.unsplash.com', '/search/photos', {
    'query': searchTerm,
    'orientation': 'landscape',
    'per_page': '20',
    'client_id': apiKey
  });

  final response = await http.get(uri);

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List results = data['results'];
    return results.map((result) => ImageData.fromUnsplashJson(result)).toList();
  } else {
    throw Exception('Failed to load images from Unsplash');
  }
}

// Future<List<ImageData>> fetchPicReImages(Ref ref) async {
//   print("Starting to load image list from pic.re");

//   List<Response> safeResponses = [];
//   int batchSize = 30; // Number of images to fetch per batch
//   int totalRequests = 0; // Counter to keep track of total requests made
//   int maxRequests = 100; // Maximum number of requests to prevent infinite loops

//   while (safeResponses.length < 20 && totalRequests < maxRequests) {
//     var responseFutures = <Future<Response>>[];
//     for (var i = 0; i < batchSize; i++) {
//       responseFutures.add(http.post(Uri.parse('https://pic.re/image')));
//     }

//     var responses = await Future.wait(responseFutures);
//     totalRequests += batchSize;

//     print("Loaded a batch of images from pic.re");

//     // Filter successful responses
//     var successfulResponses =
//         responses.where((response) => response.statusCode == 200);

//     // Filter out images with blacklisted tags
//     var newSafeResponses = successfulResponses.where((response) {
//       final data = json.decode(response.body);
//       final tags = List<String>.from(data['tags'] as List);
//       return tags.toSet().intersection({}).isEmpty;
//     }).toList();

//     safeResponses.addAll(newSafeResponses);
//   }

//   var imageData = safeResponses.map((safeResponse) {
//     final data = json.decode(safeResponse.body);
//     return ImageData.fromPicReJson(data);
//   }).toList();

//   print("Successfully loaded ${imageData.length} safe images.");

//   return imageData;
// }

ImageData? lookupImage(WidgetRef ref, String id) {
  var imageList = ref.read(imageListProvider);
  return imageList.value?.firstWhereOrNull((image) => image.id == id);
}

class ImageData {
  final String id;
  final String imageUrl;
  final String? author;
  final List<String>? tags;
  final ApiProviderType apiProviderType;

  ImageData({
    required this.id,
    required this.imageUrl,
    required this.apiProviderType,
    this.author,
    this.tags,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'imageUrl': imageUrl,
        'author': author,
        'tags': tags,
        'apiProviderType': apiProviderType.index
      };

  factory ImageData.fromJson(Map<String, dynamic> json) {
    return ImageData(
        id: json['id'],
        imageUrl: json['imageUrl'],
        author: json['author'],
        tags: json['tags'] == null ? null : List<String>.from(json['tags']),
        apiProviderType: ApiProviderType.values[json['apiProviderType'] ?? 0]);
  }

  factory ImageData.fromUnsplashJson(Map<String, dynamic> json) {
    return ImageData(
        id: json['id'],
        imageUrl: json['urls']['full'],
        apiProviderType: ApiProviderType.unsplash,
        author: json['user']['name']);
  }

  factory ImageData.fromPixabayJson(Map<String, dynamic> json) {
    return ImageData(
        id: json['id'].toString(),
        imageUrl: json['largeImageURL'],
        apiProviderType: ApiProviderType.pixabay,
        author: json['user']);
  }

  // factory ImageData.fromPicReJson(Map<String, dynamic> json) {
  //   return ImageData(
  //       id: json['_id'].toString(),
  //       imageUrl: "https://" + json['file_url'],
  //       apiProviderType: ApiProviderType.picre,
  //       author: json['author'],
  //       tags: List<String>.from(json['tags'] as List));
  // }
}
