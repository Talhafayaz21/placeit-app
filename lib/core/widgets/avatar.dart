import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Avatar — circular initials avatar. Used small ("T") in the Home header
/// and large ("T") on the Profile header card.
class Avatar extends StatelessWidget {
  final String initials;
  final double size;
  final Color backgroundColor;
  final Color foregroundColor;

  const Avatar({
    super.key,
    required this.initials,
    this.size = 40,
    this.backgroundColor = AppColors.primarySolid,
    this.foregroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
          color: foregroundColor,
        ),
      ),
    );
  }
}
