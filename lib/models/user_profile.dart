import 'package:equatable/equatable.dart';

/// UserProfile — the signed-in user shown on Home greeting + Profile screen.
class UserProfile extends Equatable {
  final String firstName;
  final String fullName;
  final String email;
  final String initials;
  final bool isGoldMember;
  final int orderCount;
  final int savedCount;
  final int designCount;
  final int activeOrders;
  final int wishlistCount;
  final int aiDesignCount;
  final String paymentLast4;
  final int savedAddressCount;

  const UserProfile({
    required this.firstName,
    required this.fullName,
    required this.email,
    required this.initials,
    required this.isGoldMember,
    required this.orderCount,
    required this.savedCount,
    required this.designCount,
    required this.activeOrders,
    required this.wishlistCount,
    required this.aiDesignCount,
    required this.paymentLast4,
    required this.savedAddressCount,
  });

  @override
  List<Object?> get props => [
        firstName,
        fullName,
        email,
        initials,
        isGoldMember,
        orderCount,
        savedCount,
        designCount,
        activeOrders,
        wishlistCount,
        aiDesignCount,
        paymentLast4,
        savedAddressCount,
      ];
}
