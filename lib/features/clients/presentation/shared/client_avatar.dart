import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// صورة العميل، ولو مفيش بتعرض أول حرف من اسمه.
class ClientAvatar extends StatelessWidget {
  const ClientAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 52,
  });

  final String name;
  final String? imageUrl;

  /// القطر قبل التحجيم.
  ///
  /// بيتحجّم بـ `.r` (أصغر نسبة بين العرض والطول) مش `.w`، عشان العنصر
  /// الدائري ميكبرش الضعف على التابلت.
  final double size;

  @override
  Widget build(BuildContext context) {
    final diameter = size.r;

    return ClipOval(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: (imageUrl == null || imageUrl!.isEmpty)
            ? _Initial(name: name, diameter: diameter)
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: AppColors.mainLight),
                errorWidget: (_, _, _) =>
                    _Initial(name: name, diameter: diameter),
              ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name, required this.diameter});

  final String name;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mainLight,
      alignment: Alignment.center,
      child: Text(
        AppFormat.initial(name),
        style: AppTextTheme.h3.copyWith(
          color: AppColors.mainAppColor,
          fontSize: (diameter * 0.4).sp,
        ),
      ),
    );
  }
}
