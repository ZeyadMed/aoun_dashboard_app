import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import 'logic/stock_alerts_bloc.dart';

/// أيقونة التنبيهات في الـ AppBar، وعليها Badge = `criticalCount` (النافد +
/// الحرج). محتاجة [StockAlertsBloc] فوق في الشجرة.
class StockAlertsAction extends StatelessWidget {
  const StockAlertsAction({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<StockAlertsBloc, int>(
      (bloc) => bloc.state.data?.summary.badgeCount ?? 0,
    );

    return IconButton(
      tooltip: 'stock_alerts.title'.tr(),
      onPressed: () => context.push(AppRouter.stockAlerts),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.error,
        label: Text(
          count > 99 ? '99+' : '$count',
          style: AppTextTheme.caption.copyWith(
            color: Colors.white,
            fontSize: 10.sp,
          ),
        ),
        child: Icon(Icons.notifications_none_rounded, size: 24.sp),
      ),
    );
  }
}
