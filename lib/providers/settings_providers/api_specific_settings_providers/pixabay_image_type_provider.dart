import 'package:hooks_riverpod/hooks_riverpod.dart';

final pixabayImageTypeProvider =
    StateProvider<String>((ref) => 'all'); // default 'all'
