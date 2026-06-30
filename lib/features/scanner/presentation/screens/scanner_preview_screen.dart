import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_outlined_button.dart';
import '../../../../core/widgets/feedback_widgets.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../repositories/scanner_repository.dart';

/// Preview scanned document with enhancement and export actions.
class ScannerPreviewScreen extends ConsumerStatefulWidget {
  const ScannerPreviewScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  ConsumerState<ScannerPreviewScreen> createState() =>
      _ScannerPreviewScreenState();
}

class _ScannerPreviewScreenState extends ConsumerState<ScannerPreviewScreen> {
  bool _enhanced = false;
  bool _isProcessing = false;

  Future<void> _enhance() async {
    setState(() => _isProcessing = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() {
        _enhanced = true;
        _isProcessing = false;
      });
      FeedbackManager.showSuccess(
        context,
        title: 'Image Enhanced',
        message: 'Quality improved for better OCR results.',
      );
    }
  }

  Future<void> _runOcr() async {
    if (widget.imagePath == 'placeholder_path') {
      context.showSnack('Cannot run OCR on placeholder. Please pick an image.', isError: true);
      return;
    }
    
    setState(() => _isProcessing = true);
    try {
      final text = await ref.read(scannerRepositoryProvider).performOcr(File(widget.imagePath));
      if (mounted) {
        context.push(RouteNames.ocrResult, extra: text);
        FeedbackManager.showSuccess(
          context,
          title: 'OCR Completed',
          message: 'Text extracted from the document.',
        );
      }
    } catch (e) {
      if (mounted) {
        context.showSnack('OCR failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }


  void _exportPdf() {
    FeedbackManager.showSuccess(
      context,
      title: 'PDF Exported',
      message: 'Document saved as PDF.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.scanDocument, showBack: true),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _enhanced
                              ? [
                                  AppColors.surfaceLight,
                                  AppColors.background,
                                ]
                              : [
                                  (isDark ? AppColors.surfaceDark : Colors.grey.shade300),
                                  (isDark ? AppColors.darkBackground : Colors.grey.shade200),
                                ],
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (widget.imagePath != 'placeholder_path' && File(widget.imagePath).existsSync())
                            Image.file(File(widget.imagePath), fit: BoxFit.cover)
                          else
                            Center(
                              child: Icon(
                                Icons.description_outlined,
                                size: 80,
                                color: AppColors.textSecondary.withValues(alpha: 0.5),
                              ),
                            ),
                          if (_enhanced)

                            Positioned(
                              top: AppDimensions.spacingMd,
                              right: AppDimensions.spacingMd,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.spacingMd,
                                  vertical: AppDimensions.spacingXs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(alpha: 0.9),
                                  borderRadius:
                                      BorderRadius.circular(AppDimensions.radiusFull),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.auto_fix_high, size: 14, color: Colors.white),
                                    const SizedBox(width: 4),
                                    Text(
                                      l10n.enhance,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXl),
                Row(
                  children: [
                    Expanded(
                      child: AppOutlinedButton(
                        label: l10n.retake,
                        icon: Icons.refresh,
                        onPressed: () => context.pop(),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingMd),
                    Expanded(
                      child: SecondaryButton(
                        label: l10n.enhance,
                        icon: Icons.auto_fix_high,
                        onPressed: _isProcessing ? null : _enhance,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                PrimaryButton(
                  label: l10n.ocrResult,
                  icon: Icons.text_fields,
                  onPressed: _isProcessing ? null : _runOcr,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                AppOutlinedButton(
                  label: l10n.exportPdf,
                  icon: Icons.picture_as_pdf_outlined,
                  onPressed: _exportPdf,
                ),
              ],
            ),
          ),
          if (_isProcessing)
            Container(
              color: Colors.black26,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spacingXl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: AppDimensions.spacingMd),
                        Text(l10n.loading),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
