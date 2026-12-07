import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:f_fitness/core/constants/app_sizes.dart';
import 'package:f_fitness/core/constants/app_strings.dart';
import 'package:f_fitness/core/theme/app_colors.dart';
import 'package:f_fitness/core/theme/app_text_styles.dart';
import 'package:f_fitness/core/widgets/buttons/primary_button.dart';

/// Editor minimalista para posicionar, centralizar e dar zoom na foto de perfil.
class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({
    required this.imageBytes,
    super.key,
  });

  final Uint8List imageBytes;

  static Future<Uint8List?> show(
    BuildContext context, {
    required Uint8List imageBytes,
  }) {
    return Navigator.of(context, rootNavigator: true).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PhotoCropScreen(imageBytes: imageBytes),
      ),
    );
  }

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _cropKey = GlobalKey();
  final _transformController = TransformationController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _confirmCrop() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final boundary = _cropKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.of(context).pop();
        return;
      }

      // Captura em ~220px para manter o Base64 leve dentro do Firestore.
      final ratio = 220.0 / boundary.size.width;
      final image = await boundary.toImage(pixelRatio: ratio.clamp(0.5, 1.5));
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (!mounted) return;
      Navigator.of(context).pop(byteData?.buffer.asUint8List());
    } catch (_) {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: _isProcessing ? null : () => Navigator.of(context).pop(),
          icon: const Icon(CupertinoIcons.xmark, color: Colors.white),
        ),
        title: Text(
          'Ajustar foto',
          style: AppTextStyles.headline.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = (MediaQuery.sizeOf(context).width - 48)
                      .clamp(220.0, 320.0);

                  return SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipOval(
                          child: RepaintBoundary(
                            key: _cropKey,
                            child: Container(
                              width: size,
                              height: size,
                              color: Colors.black,
                              child: InteractiveViewer(
                                transformationController: _transformController,
                                minScale: 1.0,
                                maxScale: 4.0,
                                boundaryMargin: EdgeInsets.all(size * 0.5),
                                child: Image.memory(
                                  widget.imageBytes,
                                  width: size,
                                  height: size,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: Container(
                            width: size,
                            height: size,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            Text(
              'Arraste e faça pinça para centralizar sua foto',
              style: AppTextStyles.subheadline.copyWith(
                color: Colors.white.withValues(alpha: 0.75),
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.lg,
                0,
                AppSizes.lg,
                AppSizes.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: AppSizes.buttonHeight,
                      child: OutlinedButton(
                        onPressed: _isProcessing
                            ? null
                            : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                          ),
                        ),
                        child: const Text(AppStrings.cancel),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Usar foto',
                      backgroundColor: AppColors.primary,
                      isLoading: _isProcessing,
                      onPressed: _confirmCrop,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
