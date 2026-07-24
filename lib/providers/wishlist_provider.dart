import 'package:flutter_riverpod/flutter_riverpod.dart';

/// WishlistNotifier — holds the set of wishlisted product ids. Kept
/// separate from the product catalog so a product's heart state is
/// consistent everywhere it's rendered (Home, Category, Search, Details)
/// without needing to mutate/re-fetch product lists.
class WishlistNotifier extends StateNotifier<Set<String>> {
  WishlistNotifier() : super(<String>{'p1'}); // p1 pre-seeded per the design mock

  bool isWishlisted(String productId) => state.contains(productId);

  void toggle(String productId) {
    final next = {...state};
    if (!next.remove(productId)) {
      next.add(productId);
    }
    state = next;
  }

  void remove(String productId) {
    final next = {...state}..remove(productId);
    state = next;
  }
}

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, Set<String>>(
  (ref) => WishlistNotifier(),
);

/// Convenience provider: is a single product currently wishlisted.
final isWishlistedProvider = Provider.family<bool, String>((ref, productId) {
  return ref.watch(wishlistProvider).contains(productId);
});
