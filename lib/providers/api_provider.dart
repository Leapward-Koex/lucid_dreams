import 'package:hooks_riverpod/hooks_riverpod.dart';

enum ApiProviderType {
  unsplash,
  pixabay,
  // picre
}

final apiProviderTypeProvider =
    StateProvider<ApiProviderType>((ref) => ApiProviderType.unsplash);
