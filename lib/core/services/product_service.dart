import 'package:dio/dio.dart';

import '../../models/category.dart';
import '../../models/product.dart';
import 'api_service.dart';

class ProductService {
  ProductService({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<List<Product>> fetchAll() async {
    try {
      final Response response = await _api.get("/products");

      final List data = response.data;

      return data
          .map(
            (e) => Product.fromJson(e),
          )
          .toList();
    } catch (e) {
      throw Exception("Failed to load products");
    }
  }

  Future<List<Product>> fetchFeatured() async {
    try {
      final Response response = await _api.get("/products/featured");

      final List data = response.data;

      return data
          .map(
            (e) => Product.fromJson(e),
          )
          .toList();
    } catch (e) {
      throw Exception("Failed to load featured products");
    }
  }

  Future<List<Product>> fetchByCategory(
    String categoryId,
  ) async {
    try {
      final Response response = await _api.get(
        "/products/category/$categoryId",
      );

      final List data = response.data;

      return data
          .map(
            (e) => Product.fromJson(e),
          )
          .toList();
    } catch (e) {
      throw Exception("Failed to load category products");
    }
  }

  Future<List<Product>> search(
    String query,
  ) async {
    try {
      final Response response = await _api.get(
        "/search",
        queryParameters: {
          "query": query,
        },
      );

      final List data = response.data;

      return data
          .map(
            (e) => Product.fromJson(e),
          )
          .toList();
    } catch (e) {
      throw Exception("Search failed");
    }
  }

  Future<List<FurnitureCategory>> fetchCategories() async {
    try {
      final Response response = await _api.get("/categories");

      final List data = response.data;

      return data
          .map(
            (e) => FurnitureCategory.fromJson(e),
          )
          .toList();
    } catch (e) {
      throw Exception("Failed to load categories");
    }
  }

  Future<Product> fetchProduct(
    String productId,
  ) async {
    try {
      final Response response = await _api.get(
        "/products/$productId",
      );

      return Product.fromJson(response.data);
    } catch (e) {
      throw Exception("Failed to load product");
    }
  }
}