import 'package:equatable/equatable.dart';
import 'cart_item.dart';

enum OrderStatus { processing, shipped, delivered, cancelled }

/// Order — a placed order, created from the cart at checkout.
class Order extends Equatable {
  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double total;
  final DateTime placedAt;
  final OrderStatus status;
  final String shippingAddress;

  const Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.placedAt,
    required this.shippingAddress,
    this.status = OrderStatus.processing,
  });

  String get statusLabel {
    switch (status) {
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  List<Object?> get props => [
        id,
        items,
        subtotal,
        deliveryFee,
        tax,
        total,
        placedAt,
        status,
        shippingAddress,
      ];
}
