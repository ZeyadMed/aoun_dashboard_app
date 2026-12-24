import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/finance_entry_model.dart';
import 'finance_form_sheet.dart';

/// "إضافة مصروف" / "إضافة إيراد" حسب التبويب الحالي.
class FinanceAddFab extends StatelessWidget {
  const FinanceAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final kind = FinanceKind.values[controller.index];
        return FloatingActionButton.extended(
          heroTag: 'finance-add',
          backgroundColor: AppColors.mainAppColor,
          foregroundColor: AppColors.whiteColor,
          onPressed: () => FinanceFormSheet.show(context, kind: kind),
          icon: Icon(Icons.add, size: 20.sp),
          label: Text(kind.key('add').tr(), style: AppTextTheme.buttonSmall),
        );
      },
    );
  }
}
