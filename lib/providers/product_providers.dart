import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../models/product.dart';
import 'repository_providers.dart';

/// Categories shown in the Home "Categories" row and used by
/// CategoryProductsScreen for the header title.
final categoriesProvider = FutureProvider<List<FurnitureCategory>>((ref) {
  return ref.watch(productRepositoryProvider).getCategories();
});

/// "Featured Furniture" row on Home.
final featuredProductsProvider = FutureProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).getFeaturedProducts();
});

/// Full catalog, used by BrowseScreen and WishlistScreen (to resolve
/// wishlisted product ids back into full Product objects).
final allProductsProvider = FutureProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).getAllProducts();
});

/// Products for a single category, used by CategoryProductsScreen.
final productsByCategoryProvider =
    FutureProvider.family<List<Product>, String>((ref, categoryId) {
  return ref.watch(productRepositoryProvider).getProductsByCategory(categoryId);
});

/// A single product looked up by id, used by ProductDetailsScreen when
/// only an id was passed via route params (falls back to the passed-in
/// Product object in most navigations, but kept for deep-linking).
/// A single product looked up by id.
final productByIdProvider =
    FutureProvider.family<Product, String>((ref, id) async {
  return await ref.watch(productRepositoryProvider).getProductById(id);
});
