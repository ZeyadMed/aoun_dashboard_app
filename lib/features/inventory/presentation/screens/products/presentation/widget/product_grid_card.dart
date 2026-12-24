import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/product_image.dart';

/// كارت المنتج في الـ Grid: الصورة (أو أيقونة)، والاسم وسعر البيع
/// والتصنيف. الموقوف عليه طبقة رمادية مكتوب عليها "موقوف".
///
/// الصورة بتاخد المساحة الفاضلة، والنص ارتفاعه ثابت ([infoExtent]) —
/// محسوب من مقاسات الخط عشان يفضل مظبوط على التابلت.
class ProductGridCard extends StatelessWidget {
  const ProductGridCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  /// ارتفاع سطر النص — ثابت في الكارت عشان الحساب يبقى مضبوط.
  static const double _lineHeight = 1.35;

  static TextStyle get _nameStyle => AppTextTheme.body2.copyWith(
    fontWeight: FontWeight.w600,
    height: _lineHeight,
  );

  static TextStyle get _priceStyle => AppTextTheme.body2.copyWith(
    color: AppColors.mainAppColor,
    fontWeight: FontWeight.w700,
    height: _lineHeight,
  );

  static TextStyle get _categoryStyle =>
      AppTextTheme.caption.copyWith(fontSize: 11.sp, height: _lineHeight);

  /// ارتفاع جزء النص تحت الصورة.
  static double infoExtent() =>
      20.h + // padding
      _nameStyle.fontSize! * _lineHeight * 2 +
      4.h +
      _priceStyle.fontSize! * _lineHeight +
      2.h +
      _categoryStyle.fontSize! * _lineHeight +
      2; // border

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: ProductImage(imageUrl: product.imageUrl)),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: _nameStyle.fontSize! * _lineHeight * 2,
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: _nameStyle,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          AppFormat.money(product.sellingPrice),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _priceStyle,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          product.categoryName ?? 'products.no_category'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _categoryStyle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!product.isActive) const _InactiveOverlay(),
            ],
          ),
        ),
      ),
    );
  }
}

class _InactiveOverlay extends StatelessWidget {
  const _InactiveOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        color: AppColors.bgTertiary.withValues(alpha: 0.7),
        alignment: Alignment.center,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColors.textSecondary,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            'products.inactive'.tr(),
            style: AppTextTheme.caption.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
