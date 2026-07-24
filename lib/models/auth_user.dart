import 'package:equatable/equatable.dart';

/// AuthUser — the authenticated user's identity. Kept separate from
/// UserProfile (which holds app-domain stats like order/wishlist counts)
/// so auth concerns don't leak into profile display logic.
class AuthUser extends Equatable {
  final String id;
  final String email;
  final String fullName;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
  });

  @override
  List<Object?> get props => [id, email, fullName];
}
