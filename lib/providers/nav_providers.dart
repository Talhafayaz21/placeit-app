import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';

/// Mock signed-in user matching the Home greeting and Profile header.
final userProfileProvider = Provider<UserProfile>((ref) => const UserProfile(
      firstName: 'Talha',
      fullName: 'Talha Rahman',
      email: 'talha@email.com',
      initials: 'T',
      isGoldMember: true,
      orderCount: 3,
      savedCount: 12,
      designCount: 5,
      activeOrders: 3,
      wishlistCount: 12,
      aiDesignCount: 5,
      paymentLast4: '4242',
      savedAddressCount: 2,
    ));

/// Currently selected bottom navigation tab index (0=Home, 1=Browse,
/// 2=camera FAB (not a tab), 3=Saved, 4=Profile).
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

/// Current onboarding page index for the PageView dot indicator.
final onboardingPageProvider = StateProvider<int>((ref) => 0);
