import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

class OrdersNotifier extends StateNotifier<List<Order>> {
  OrdersNotifier() : super(const []);

  Order placeOrder({
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double tax,
    required double total,
    required String shippingAddress,
  }) {
    final order = Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      total: total,
      placedAt: DateTime.now(),
      shippingAddress: shippingAddress,
    );
    state = [order, ...state];
    return order;
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<Order>>(
  (ref) => OrdersNotifier(),
);
