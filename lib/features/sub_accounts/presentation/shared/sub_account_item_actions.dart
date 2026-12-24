import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';

/// BottomSheet "تعديل / حذف" لعنصر (حساب، سند، تحويل) — بيتفتح بالضغط
/// المطوّل أو بالسحب ([SubAccountSwipeActions]).
abstract final class SubAccountItemActions {
  const SubAccountItemActions._();

  /// [deleteDisabledReason] (مترجم) → الحذف بيظهر disabled وتحته السبب.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    String? deleteDisabledReason,
  }) async {
    final action = await showModalBottomSheet<_Action>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(title: title),
            ListTile(
              leading: Icon(Icons.edit_outlined, size: 22.sp),
              title: Text('common.edit'.tr(), style: AppTextTheme.body1),
              onTap: () => Navigator.of(sheetContext).pop(_Action.edit),
            ),
            ListTile(
              enabled: deleteDisabledReason == null,
              leading: Icon(
                Icons.delete_outline,
                size: 22.sp,
                color: deleteDisabledReason == null
                    ? AppColors.error
                    : AppColors.textHint,
              ),
              title: Text(
                'common.delete'.tr(),
                style: AppTextTheme.body1.copyWith(
                  color: deleteDisabledReason == null
                      ? AppColors.error
                      : AppColors.textHint,
                ),
              ),
              subtitle: deleteDisabledReason == null
                  ? null
                  : Text(deleteDisabledReason, style: AppTextTheme.caption),
              onTap: () => Navigator.of(sheetContext).pop(_Action.delete),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );

    switch (action) {
      case _Action.edit:
        onEdit();
      case _Action.delete:
        onDelete();
      case null:
        break;
    }
  }
}

enum _Action { edit, delete }

/// السحب على العنصر (في أي اتجاه) بيفتح [onSwipe] من غير ما يشيله من
/// الليستة. [enabled] = `false` → مفيش سحب.
class SubAccountSwipeActions extends StatelessWidget {
  const SubAccountSwipeActions({
    super.key,
    required this.itemKey,
    required this.onSwipe,
    required this.child,
    this.enabled = true,
  });

  final Object itemKey;
  final VoidCallback onSwipe;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Dismissible(
      key: ValueKey(itemKey),
      confirmDismiss: (_) async {
        onSwipe();
        return false;
      },
      background: const _SwipeBackground(
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: const _SwipeBackground(
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: child,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.alignment});

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: AppColors.mainLight,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(
        Icons.more_horiz_rounded,
        size: 24.sp,
        color: AppColors.mainAppColor,
      ),
    );
  }
}
