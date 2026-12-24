import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

/// الصورة بالحجم الكامل مع تكبير بالأصابع (InteractiveViewer).
abstract final class ProductImageViewer {
  const ProductImageViewer._();

  static Future<void> show(BuildContext context, String url) =>
      showDialog<void>(
        context: context,
        barrierColor: Colors.black87,
        builder: (dialogContext) => Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  maxScale: 5,
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.contain,
                      placeholder: (_, _) => const Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                      errorWidget: (_, _, _) => Icon(
                        Icons.broken_image_outlined,
                        size: 48.sp,
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: MediaQuery.of(dialogContext).padding.top + 8.h,
                end: 8.w,
                child: IconButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: Icon(Icons.close, size: 26.sp, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
}
