import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

/// صورة المنتج من الـ API بتملى المساحة اللي حواليها (المقاس من الأب)،
/// ولو مفيش صورة أو فشلت بتظهر أيقونة بدالها.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, this.imageUrl, this.iconSize = 36});

  final String? imageUrl;

  /// مقاس الأيقونة البديلة قبل التحجيم.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) return _Placeholder(iconSize: iconSize);

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) => Container(color: AppColors.bgTertiary),
      errorWidget: (_, _, _) => _Placeholder(iconSize: iconSize),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mainLight,
      alignment: Alignment.center,
      child: Icon(
        Icons.inventory_2_outlined,
        size: iconSize.sp,
        color: AppColors.mainAppColor.withValues(alpha: 0.5),
      ),
    );
  }
}
