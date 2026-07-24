import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

/// CartNotifier — all cart business logic lives here, not in widgets.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super(const []);

  void addProduct(
    Product product, {
    int quantity = 1,
    String? color,
    String? material,
    String? size,
  }) {
    final incoming = CartItem(
      product: product,
      quantity: quantity,
      selectedColor: color,
      selectedMaterial: material,
      selectedSize: size,
    );

    final existingIndex =
        state.indexWhere((item) => item.lineId == incoming.lineId);

    if (existingIndex != -1) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            state[i].copyWith(quantity: state[i].quantity + quantity)
          else
            state[i],
      ];
    } else {
      state = [...state, incoming];
    }
  }

  void removeLine(String lineId) {
    state = state.where((item) => item.lineId != lineId).toList();
  }

  void setQuantity(String lineId, int quantity) {
    if (quantity <= 0) {
      removeLine(lineId);
      return;
    }
    state = [
      for (final item in state)
        if (item.lineId == lineId) item.copyWith(quantity: quantity) else item,
    ];
  }

  void incrementQuantity(String lineId) {
    final item = state.firstWhere((i) => i.lineId == lineId);
    setQuantity(lineId, item.quantity + 1);
  }

  void decrementQuantity(String lineId) {
    final item = state.firstWhere((i) => i.lineId == lineId);
    setQuantity(lineId, item.quantity - 1);
  }

  void clear() {
    state = const [];
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);

/// Total number of units in the cart, shown as a badge on the cart icon.
final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
});

/// PlaceIt AI pricing rules: flat delivery fee under a free-shipping
/// threshold, 8% tax on subtotal.
const double _deliveryFee = 25.0;
const double _freeDeliveryThreshold = 1000.0;
const double _taxRate = 0.08;

final cartSubtotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<double>(0, (sum, item) => sum + item.lineTotal);
});

final cartDeliveryFeeProvider = Provider<double>((ref) {
  final subtotal = ref.watch(cartSubtotalProvider);
  if (subtotal == 0) return 0;
  return subtotal >= _freeDeliveryThreshold ? 0 : _deliveryFee;
});

final cartTaxProvider = Provider<double>((ref) {
  final subtotal = ref.watch(cartSubtotalProvider);
  return subtotal * _taxRate;
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartSubtotalProvider) +
      ref.watch(cartDeliveryFeeProvider) +
      ref.watch(cartTaxProvider);
});
