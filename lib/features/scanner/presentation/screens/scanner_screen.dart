import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';

/// Document scanner with camera placeholder and gallery import.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final _picker = ImagePicker();
  bool _isPicking = false;

  Future<void> _pickFromGallery() async {
    setState(() => _isPicking = true);
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        context.push(RouteNames.scannerPreview, extra: file.path);
      }
    } catch (_) {
      if (mounted) {
        context.showSnack('Failed to pick image', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _capturePlaceholder() {
    // In a real app, this would use camera package to take a picture.
    // For now, we'll just use a placeholder path or simulate it.
    context.push(RouteNames.scannerPreview, extra: 'placeholder_path');
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.scanDocument, showBack: true),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingLg),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: isDark ? AppColors.surfaceDark : Colors.black87,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.document_scanner_outlined,
                            size: 72,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                          const SizedBox(height: AppDimensions.spacingMd),
                          Text(
                            l10n.camera,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white70,
                                ),
                          ),
                          const SizedBox(height: AppDimensions.spacingSm),
                          Text(
                            'Position document within the frame',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.white54,
                                ),
                          ),
                        ],
                      ),
                    ),
                    _ScannerOverlay(isDark: isDark),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacingLg,
              0,
              AppDimensions.spacingLg,
              AppDimensions.spacingXl,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isPicking ? null : _pickFromGallery,
                    icon: _isPicking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.gallery),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingLg),
                _CaptureButton(onTap: _capturePlaceholder),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScannerFramePainter(isDark: isDark),
      child: const SizedBox.expand(),
    );
  }
}

class _ScannerFramePainter extends CustomPainter {
  _ScannerFramePainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 32.0;
    final rect = Rect.fromLTWH(
      inset,
      size.height * 0.12,
      size.width - inset * 2,
      size.height * 0.62,
    );

    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    final full = Path()..addRect(Offset.zero & size);
    final hole = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(AppDimensions.radiusMd)),
      );
    canvas.drawPath(Path.combine(PathOperation.difference, full, hole), overlayPaint);

    final borderPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(AppDimensions.radiusMd)),
      borderPaint,
    );

    final cornerPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const cornerLen = 24.0;
    final corners = [
      (rect.topLeft, [Offset(cornerLen, 0), Offset(0, cornerLen)]),
      (rect.topRight, [Offset(-cornerLen, 0), Offset(0, cornerLen)]),
      (rect.bottomLeft, [Offset(cornerLen, 0), Offset(0, -cornerLen)]),
      (rect.bottomRight, [Offset(-cornerLen, 0), Offset(0, -cornerLen)]),
    ];

    for (final (origin, deltas) in corners) {
      canvas.drawLine(origin, origin + deltas[0], cornerPaint);
      canvas.drawLine(origin, origin + deltas[1], cornerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 4),
        ),
        child: Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
          ),
        ),
      ),
    );
  }
}
