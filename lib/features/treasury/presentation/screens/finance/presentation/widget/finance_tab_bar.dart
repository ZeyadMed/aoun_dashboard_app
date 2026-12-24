import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/finance_entry_model.dart';

/// تبويبات "مصروفات | إيرادات" — محتاجة `DefaultTabController` فوقها.
class FinanceTabBar extends StatelessWidget {
  const FinanceTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgPrimary,
      padding: EdgeInsets.symmetric(
        horizontal: context.contentHorizontalPadding(0),
      ),
      child: TabBar(
        labelStyle: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
        unselectedLabelStyle: AppTextTheme.body2,
        labelColor: AppColors.mainAppColor,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.mainAppColor,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.border,
        tabs: [
          for (final kind in FinanceKind.values)
            Tab(text: kind.key('tab').tr()),
        ],
      ),
    );
  }
}
