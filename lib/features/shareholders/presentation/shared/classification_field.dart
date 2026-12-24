import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../treasury/models/voucher_model.dart';
import '../../../treasury/presentation/screens/voucher_form/presentation/logic/capital_classifications_bloc.dart';
import 'classification_form_sheet.dart';

/// اختيار تصنيف رأس المال (اختياري)، وزرار "+ تصنيف جديد" بيضيف تصنيف
/// ويختاره على طول.
///
/// محتاج [CapitalClassificationsBloc] فوق في الشجرة.
class ClassificationField extends StatelessWidget {
  const ClassificationField({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.fallbackName,
  });

  final int? selectedId;
  final ValueChanged<int?> onChanged;

  /// الاسم لو التصنيف مش في أول 50 (التعديل مثلاً).
  final String? fallbackName;

  Future<void> _create(BuildContext context) async {
    final bloc = context.read<CapitalClassificationsBloc>();
    final created = await ClassificationFormSheet.show(context);
    if (created == null) return;
    bloc.add(const LoadCapitalClassificationsEvent());
    onChanged(created.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CapitalClassificationsBloc, CapitalClassificationsState>(
      builder: (context, state) {
        final options = [...?state.data];
        final selected = selectedId;
        // التصنيف الجديد أو اللي مش في أول 50 يفضل ظاهر.
        if (selected != null && !options.any((o) => o.id == selected)) {
          options.add(
            CapitalClassification(
              id: selected,
              name: fallbackName ?? '#$selected',
            ),
          );
        }
        final loading =
            state.status == Status.loading || state.status == Status.initial;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppFieldLabel(
                    label: 'shareholders.classification'.tr(),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _create(context),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                  ),
                  icon: Icon(Icons.add, size: 16.sp),
                  label: Text(
                    'shareholders.new_classification'.tr(),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.mainAppColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            DropdownButtonFormField<int?>(
              key: ValueKey('classification-${options.length}-$selected'),
              initialValue: selected,
              isExpanded: true,
              onChanged: onChanged,
              hint: Text(
                loading && options.isEmpty
                    ? 'common.loading'.tr()
                    : 'shareholders.no_classification'.tr(),
                style: AppTextTheme.caption,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.category_outlined,
                  size: 18.sp,
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: AppColors.bgSecondary,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 12.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: [
                DropdownMenuItem<int?>(
                  child: Text(
                    'shareholders.no_classification'.tr(),
                    style: AppTextTheme.body2,
                  ),
                ),
                for (final o in options)
                  DropdownMenuItem<int?>(
                    value: o.id,
                    child: Text(
                      o.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2,
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
