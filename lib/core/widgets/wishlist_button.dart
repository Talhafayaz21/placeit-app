import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// WishlistButton — dark translucent circular heart button overlaid on
/// product card images.
class WishlistButton extends StatelessWidget {
  final bool isActive;
  final VoidCallback? onTap;

  const WishlistButton({super.key, this.isActive = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.heartButtonBg,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isActive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 16,
          color: isActive ? AppColors.danger : Colors.white,
        ),
      ),
    );
  }
}
