import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../core/theme/colors.dart';

class FurnitureCategory extends Equatable {
  final String id;
  final String name;
  final IconData icon;
  final Color backgroundColor;

  const FurnitureCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.backgroundColor,
  });

  factory FurnitureCategory.fromJson(Map<String, dynamic> json) {
    return FurnitureCategory(
      id: json["id"],
      name: json["name"],
      icon: _iconFromId(json["id"]),
      backgroundColor: _colorFromId(json["id"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
    };
  }

  static IconData _iconFromId(String id) {
    switch (id) {
      case "living_room":
        return Icons.weekend_outlined;

      case "bedroom":
        return Icons.bed_outlined;

      case "lighting":
        return Icons.lightbulb_outline;

      case "kitchen":
        return Icons.kitchen_outlined;

      case "office":
        return Icons.desktop_windows_outlined;

      case "outdoor":
        return Icons.local_florist_outlined;

      default:
        return Icons.category_outlined;
    }
  }

  static Color _colorFromId(String id) {
    switch (id) {
      case "living_room":
        return AppColors.categoryLivingRoom;

      case "bedroom":
        return AppColors.categoryBedroom;

      case "lighting":
        return AppColors.categoryLighting;

      case "kitchen":
        return AppColors.categoryKitchen;

      case "office":
        return AppColors.categoryOffice;

      case "outdoor":
        return AppColors.categoryOutdoor;

      default:
        return Colors.grey;
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        icon,
        backgroundColor,
      ];
}