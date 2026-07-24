import 'dart:typed_data';
import 'package:equatable/equatable.dart';

/// SavedDesign — a saved AR room layout (screenshot + placed items),
/// created from ARCameraScreen's "Save design" action.
///
/// `thumbnailBytes` holds the PNG captured directly from the AR view
/// (no backend upload yet, so nothing to host a URL for). `thumbnailUrl`
/// stays available for future backend-hosted designs.
class SavedDesign extends Equatable {
  final String id;
  final String name;
  final String thumbnailUrl;
  final Uint8List? thumbnailBytes;
  final DateTime createdAt;
  final List<String> productIds;

  const SavedDesign({
    required this.id,
    required this.name,
    this.thumbnailUrl = '',
    this.thumbnailBytes,
    required this.createdAt,
    this.productIds = const [],
  });

  @override
  List<Object?> get props =>
      [id, name, thumbnailUrl, thumbnailBytes, createdAt, productIds];
}
