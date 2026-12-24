import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/product_image.dart';

/// صورة المنتج: معاينة مربعة وزرار اختيار (كاميرا أو معرض) → قص 1:1.
///
/// مسموح jpg و png و webp بس. مفيش طريقة لمسح الصورة على السيرفر، فالزرار
/// في التعديل "تغيير الصورة" بس.
class ProductImageField extends StatelessWidget {
  const ProductImageField({
    super.key,
    required this.onPicked,
    this.image,
    this.imageUrl,
  });

  final ValueChanged<File> onPicked;

  /// الصورة الجديدة (لو اتختارت).
  final File? image;

  /// الصورة الحالية من السيرفر (في التعديل).
  final String? imageUrl;

  Future<void> _pick(BuildContext context) async {
    final result = await ImageCropHelper.pickSquare(context);
    if (!context.mounted) return;
    switch (result.status) {
      case PickedImageStatus.picked:
        onPicked(result.file!);
      case PickedImageStatus.unsupported:
        AppSnack.error(context, 'products.image_unsupported'.tr());
      case PickedImageStatus.cancelled:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = image != null || (imageUrl?.isNotEmpty ?? false);
    final size = 140.r;

    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _pick(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox.square(
                dimension: size,
                child: image != null
                    ? Image.file(image!, fit: BoxFit.cover)
                    : ProductImage(imageUrl: imageUrl, iconSize: 44),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          TextButton.icon(
            onPressed: () => _pick(context),
            icon: Icon(
              Icons.photo_camera_outlined,
              size: 18.sp,
              color: AppColors.mainAppColor,
            ),
            label: Text(
              (hasImage ? 'products.change_image' : 'products.pick_image').tr(),
              style: AppTextTheme.caption.copyWith(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
