import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../repositories/product_repository.dart';

/// Single shared instances of each repository, injected into every
/// feature provider below instead of being constructed inline.
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);
