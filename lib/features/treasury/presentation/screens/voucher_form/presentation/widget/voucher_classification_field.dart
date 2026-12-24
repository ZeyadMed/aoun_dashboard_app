import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/capital_classifications_bloc.dart';
import 'voucher_form_controller.dart';

/// تصنيف رأس المال لسند المساهم — اختياري.
class VoucherClassificationField extends StatelessWidget {
  const VoucherClassificationField({super.key, required this.controller});

  final VoucherFormController controller;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CapitalClassificationsBloc, CapitalClassificationsState>(
      builder: (context, state) {
        final options = state.data ?? const [];
        final selected = controller.classificationId;
        final loading =
            state.status == Status.loading || state.status == Status.initial;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(label: 'vouchers.classification'.tr()),
            SizedBox(height: 6.h),
            DropdownButtonFormField<int?>(
              key: ValueKey('classification-${options.length}-$selected'),
              initialValue: options.any((o) => o.id == selected)
                  ? selected
                  : null,
              isExpanded: true,
              onChanged: (id) => controller.classificationId = id,
              hint: Text(
                loading && options.isEmpty
                    ? 'common.loading'.tr()
                    : 'vouchers.no_classification'.tr(),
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
                    'vouchers.no_classification'.tr(),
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
            if (state.status == Status.failure && options.isEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => context
                      .read<CapitalClassificationsBloc>()
                      .add(const LoadCapitalClassificationsEvent()),
                  icon: Icon(Icons.refresh, size: 16.sp),
                  label: Text('common.retry'.tr(), style: AppTextTheme.caption),
                ),
              ),
          ],
        );
      },
    );
  }
}
