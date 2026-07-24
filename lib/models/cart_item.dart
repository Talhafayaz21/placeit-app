import 'package:equatable/equatable.dart';
import 'product.dart';

/// CartItem — a product plus a quantity and the selected variant options
/// (color/material/size), as chosen on ProductDetailsScreen.
class CartItem extends Equatable {
  final Product product;
  final int quantity;
  final String? selectedColor;
  final String? selectedMaterial;
  final String? selectedSize;

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedColor,
    this.selectedMaterial,
    this.selectedSize,
  });

  /// Unique key so the same product with different variants is a distinct
  /// line item in the cart.
  String get lineId =>
      '${product.id}_${selectedColor ?? ''}_${selectedMaterial ?? ''}_${selectedSize ?? ''}';

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
      selectedColor: selectedColor,
      selectedMaterial: selectedMaterial,
      selectedSize: selectedSize,
    );
  }

  @override
  List<Object?> get props =>
      [product, quantity, selectedColor, selectedMaterial, selectedSize];
}
