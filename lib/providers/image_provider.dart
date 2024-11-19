import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:lucid_dreams/providers/search_term_provider.dart';

final imageListProvider = FutureProvider<List<ImageData>>((ref) async {
  final searchTerm = ref.watch(searchTermProvider);
  final apiKey = dotenv.env['PIXABAY_API_KEY'];

  if (apiKey == null || apiKey.isEmpty) {
    throw Exception('Pixabay API Key not found in .env file');
  }

  final response = await http.get(Uri.parse(
      'https://pixabay.com/api/?key=$apiKey&q=${Uri.encodeComponent(searchTerm)}&image_type=photo&per_page=3'));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List hits = data['hits'];
    return hits.map((hit) => ImageData.fromJson(hit)).toList();
  } else {
    throw Exception('Failed to load images');
  }
});

class ImageData {
  final int id;
  final String largeImageURL;

  ImageData({required this.id, required this.largeImageURL});

  factory ImageData.fromJson(Map<String, dynamic> json) {
    return ImageData(
      id: json['id'],
      largeImageURL: json['largeImageURL'],
    );
  }
}
