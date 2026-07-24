import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import 'repository_providers.dart';

/// Current text in the search field, updated on every keystroke.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Live-filtered results, recomputed whenever searchQueryProvider changes.
final searchResultsProvider = FutureProvider<List<Product>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return Future.value(const <Product>[]);
  return ref.watch(productRepositoryProvider).searchProducts(query);
});
