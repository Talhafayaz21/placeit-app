import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/radius.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/typography.dart';
import '../../models/product.dart';
import '../../models/saved_design.dart';
import '../../providers/saved_designs_provider.dart';

/// ARCameraScreen — opens the device camera and lets the user place,
/// move, rotate, and scale a furniture item over the live feed, then
/// save the result as a SavedDesign or take a screenshot.
///
/// ── Honest scope note ──────────────────────────────────────────────
/// This is a real camera feed with a manually-manipulable overlay, not
/// true markerless AR plane detection. Real floor/surface detection
/// (ARKit `ARSCNView` / ARCore `Sceneform`) needs a plugin like
/// `ar_flutter_plugin`, `arkit_plugin`, or `arcore_flutter_plugin`, plus
/// testing on a physical device — none of which is possible in this
/// sandbox. What's implemented here: a live camera preview, a "Detect
/// Floor" toggle that shows a perspective grid as a *visual stand-in*
/// for a detected plane (not a real depth/plane result), and full
/// gesture-based move/rotate/scale of the furniture sprite, which is
/// the interaction model real AR placement UIs use once a plane exists.
/// Swap the grid + sprite for an ARKit/ARCore session's plane anchors
/// and node when you're ready to wire up real AR — the save/screenshot
/// logic below doesn't need to change.
///
/// ── Platform setup required ────────────────────────────────────────
/// This project ships lib/ + assets/ only. Before this screen can run
/// on a device/simulator, generate the native platform folders and add
/// camera permissions:
///   1. `flutter create .` in the project root (adds android/, ios/, etc.)
///   2. Android: add to android/app/src/main/AndroidManifest.xml:
///        <uses-permission android:name="android.permission.CAMERA" />
///   3. iOS: add to ios/Runner/Info.plist:
///        <key>NSCameraUsageDescription</key>
///        <string>PlaceIt AI needs your camera to preview furniture in your room.</string>
class ARCameraScreen extends ConsumerStatefulWidget {
  /// Optional product to preview, passed via `context.push(AppRoutes.arCamera, extra: product)`.
  final Product? product;

  const ARCameraScreen({super.key, this.product});

  @override
  ConsumerState<ARCameraScreen> createState() => _ARCameraScreenState();
}

class _ARCameraScreenState extends ConsumerState<ARCameraScreen> {
  CameraController? _controller;
  bool _permissionDenied = false;
  bool _floorDetected = false;

  final GlobalKey _captureKey = GlobalKey();

  // Furniture sprite transform state.
  Offset _position = const Offset(120, 260);
  double _scale = 1.0;
  double _rotation = 0.0;

  // Gesture-start snapshots, so onScaleUpdate deltas apply cleanly.
  Offset _startPosition = Offset.zero;
  double _startScale = 1.0;
  double _startRotation = 0.0;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() => _permissionDenied = true);
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _permissionDenied = true);
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);
    } catch (_) {
      setState(() => _permissionDenied = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<Uint8List?> _captureView() async {
    try {
      final boundary =
          _captureKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveDesign() async {
    final bytes = await _captureView();
    if (bytes == null) return;

    final design = SavedDesign(
      id: 'design_${DateTime.now().millisecondsSinceEpoch}',
      name: widget.product != null
          ? '${widget.product!.name} Room'
          : 'AR Design ${DateTime.now().hour}:${DateTime.now().minute}',
      thumbnailBytes: bytes,
      createdAt: DateTime.now(),
      productIds: widget.product != null ? [widget.product!.id] : const [],
    );
    ref.read(savedDesignsProvider.notifier).addDesign(design);

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Design saved!')));
    }
  }

  Future<void> _takeScreenshot() async {
    final bytes = await _captureView();
    if (bytes == null || !mounted) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: AppRadius.mdRadius,
                child: Image.memory(bytes),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Screenshot captured. Save it as a design to find it later.',
                style: AppTypography.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _saveDesign();
                      },
                      child: const Text('Save Design'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              key: _captureKey,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildCameraLayer(),
                  if (_floorDetected) const _FloorGrid(),
                  _buildFurnitureSprite(),
                ],
              ),
            ),
            _buildTopBar(context),
            _buildBottomToolbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraLayer() {
    if (_permissionDenied) {
      return Container(
        color: AppColors.background,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt_outlined, size: 48, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Camera permission is required to use AR preview.',
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextButton(
              onPressed: openAppSettings,
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return CameraPreview(_controller!);
  }

  Widget _buildFurnitureSprite() {
    if (_controller == null || _permissionDenied) return const SizedBox.shrink();

    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onScaleStart: (details) {
          _startPosition = _position;
          _startScale = _scale;
          _startRotation = _rotation;
        },
        onScaleUpdate: (details) {
          setState(() {
            _position = _startPosition + details.focalPointDelta;
            _scale = (_startScale * details.scale).clamp(0.4, 3.0);
            _rotation = _startRotation + details.rotation;
          });
        },
        child: Transform.rotate(
          angle: _rotation,
          child: Transform.scale(
            scale: _scale,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.25),
                borderRadius: AppRadius.lgRadius,
                border: Border.all(color: AppColors.primaryLight, width: 2),
              ),
              child: widget.product != null
                  ? ClipRRect(
                      borderRadius: AppRadius.lgRadius,
                      child: Image.network(widget.product!.imageUrl, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.chair_alt_rounded, color: Colors.white, size: 48),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: AppSpacing.md,
      left: AppSpacing.screenPadding,
      right: AppSpacing.screenPadding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleIconButton(
            icon: Icons.close_rounded,
            onTap: () => context.canPop() ? context.pop() : null,
          ),
          _CircleIconButton(
            icon: _floorDetected ? Icons.grid_on_rounded : Icons.grid_off_rounded,
            label: _floorDetected ? 'Floor Detected' : 'Detect Floor',
            onTap: () => setState(() => _floorDetected = !_floorDetected),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomToolbar() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: AppSpacing.xl,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ToolbarButton(
            icon: Icons.camera_alt_rounded,
            label: 'Screenshot',
            onTap: _takeScreenshot,
          ),
          const SizedBox(width: AppSpacing.xxl),
          _ToolbarButton(
            icon: Icons.bookmark_add_rounded,
            label: 'Save Design',
            isPrimary: true,
            onTap: _saveDesign,
          ),
        ],
      ),
    );
  }
}

class _FloorGrid extends StatelessWidget {
  const _FloorGrid();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _FloorGridPainter()),
    );
  }
}

/// Draws a simple perspective grid in the bottom half of the screen as a
/// visual stand-in for a detected floor plane. Not derived from real
/// depth data — see the class-level doc comment on ARCameraScreen.
class _FloorGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryLight.withValues(alpha: 0.5)
      ..strokeWidth = 1;

    final horizon = size.height * 0.55;
    final vanishX = size.width / 2;

    for (int i = -4; i <= 4; i++) {
      final xBottom = vanishX + i * (size.width / 6);
      canvas.drawLine(Offset(vanishX, horizon), Offset(xBottom, size.height), paint);
    }
    for (double t = 0.15; t < 1.0; t += 0.15) {
      final y = horizon + (size.height - horizon) * t;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: label != null ? 14 : 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          borderRadius: AppRadius.pillRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            if (label != null) ...[
              const SizedBox(width: 6),
              Text(label!, style: AppTypography.caption.copyWith(color: Colors.white)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _ToolbarButton({
    required this.icon,
    required this.label,
    this.isPrimary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isPrimary ? AppColors.primarySolid : Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: AppTypography.caption.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}
