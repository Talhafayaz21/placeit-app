import '../models/category.dart';
import '../models/product.dart';
import '../core/services/product_service.dart';

class ProductRepository {
  ProductRepository({ProductService? service})
      : _service = service ?? ProductService();

  final ProductService _service;

  Future<List<Product>> getFeaturedProducts() {
    return _service.fetchFeatured();
  }

  Future<List<Product>> getAllProducts() {
    return _service.fetchAll();
  }

  Future<List<Product>> getProductsByCategory(
    String categoryId,
  ) {
    return _service.fetchByCategory(categoryId);
  }

  Future<List<Product>> searchProducts(
    String query,
  ) {
    return _service.search(query);
  }

  Future<List<FurnitureCategory>> getCategories() {
    return _service.fetchCategories();
  }

  Future<Product> getProductById(
    String id,
  ) {
    return _service.fetchProduct(id);
  }
}