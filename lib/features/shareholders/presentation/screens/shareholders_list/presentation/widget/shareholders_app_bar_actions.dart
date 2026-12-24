import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';

/// أزرار الـ AppBar: التصنيفات، وسجل التسويات، وتوزيع الأرباح.
class ShareholdersAppBarActions extends StatelessWidget {
  const ShareholdersAppBarActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'shareholders.classifications_title'.tr(),
          onPressed: () => context.push(AppRouter.capitalClassifications),
          icon: Icon(Icons.category_outlined, size: 22.sp),
        ),
        IconButton(
          tooltip: 'shareholders.settlements_title'.tr(),
          onPressed: () => context.push(AppRouter.profitSettlements),
          icon: Icon(Icons.history_rounded, size: 22.sp),
        ),
        IconButton(
          tooltip: 'shareholders.distribution_title'.tr(),
          onPressed: () => context.push(AppRouter.profitDistribution),
          icon: Icon(Icons.pie_chart_outline_rounded, size: 22.sp),
        ),
      ],
    );
  }
}
