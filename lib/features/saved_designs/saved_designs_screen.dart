import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/simple_screen_header.dart';
import '../../models/saved_design.dart';
import '../../providers/saved_designs_provider.dart';

/// SavedDesignsScreen — saved AR room layouts, with delete.
class SavedDesignsScreen extends ConsumerWidget {
  const SavedDesignsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final designs = ref.watch(savedDesignsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SimpleScreenHeader(title: 'Saved Designs'),
            Expanded(
              child: designs.isEmpty
                  ? Center(
                      child: Text('No saved designs yet.\nTry the AR camera to create one!',
                          textAlign: TextAlign.center, style: AppTypography.body),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.screenPadding),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: AppSpacing.lg,
                        crossAxisSpacing: AppSpacing.lg,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: designs.length,
                      itemBuilder: (context, i) => _DesignCard(design: designs[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesignCard extends ConsumerWidget {
  final SavedDesign design;
  const _DesignCard({required this.design});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: design.thumbnailBytes != null
                      ? Image.memory(design.thumbnailBytes!, fit: BoxFit.cover)
                      : Image.network(
                          design.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: AppColors.surfaceElevated),
                        ),
                ),
                Positioned(
                  top: AppSpacing.xs,
                  right: AppSpacing.xs,
                  child: GestureDetector(
                    onTap: () =>
                        ref.read(savedDesignsProvider.notifier).removeDesign(design.id),
                    child: Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.delete_outline_rounded,
                          size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(design.name, style: AppTypography.cardTitle, maxLines: 1),
          ),
        ],
      ),
    );
  }
}
