import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// خيار في شيت الفلتر. [id] = `null` يعني "الكل".
class FinanceOption {
  const FinanceOption(this.id, this.label);

  final int? id;

  /// نص مترجم جاهز أو اسم من السيرفر.
  final String label;
}

/// BottomSheet اختيار خيار واحد (الخزنة أو المندوب) في الفلاتر.
///
/// بترجع الخيار المختار، و`null` لو اتقفلت من غير اختيار.
abstract final class FinanceOptionSheet {
  const FinanceOptionSheet._();

  static Future<FinanceOption?> show(
    BuildContext context, {
    required String title,
    required List<FinanceOption> options,
    required int? selectedId,
    bool loading = false,
  }) => showModalBottomSheet<FinanceOption>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: sheetContext.screenHeight * 0.7,
        maxWidth: sheetContext.isTablet ? 600 : double.infinity,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetHeader(title: title),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsetsDirectional.only(bottom: 16.h),
              children: [
                for (final option in options)
                  _OptionTile(
                    option: option,
                    selected: option.id == selectedId,
                  ),
                if (loading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Text(
                      'common.loading'.tr(),
                      textAlign: TextAlign.center,
                      style: AppTextTheme.caption,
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

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.selected});

  final FinanceOption option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsetsDirectional.symmetric(horizontal: 20.w),
      onTap: () => Navigator.of(context).pop(option),
      title: Text(
        option.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body2.copyWith(
          color: selected ? AppColors.mainAppColor : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: selected
          ? Icon(
              Icons.check_rounded,
              size: 20.sp,
              color: AppColors.mainAppColor,
            )
          : null,
    );
  }
}
