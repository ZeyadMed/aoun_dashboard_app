import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import 'finance_representative_options.dart';

/// اختيار المندوب في فورم المصروف/الإيراد (للأدمن بس). "الإدارة" (0)
/// أول خيار. [currentName] اسم المندوب الحالي في التعديل، عشان يظهر حتى
/// لو الليستة لسه متحمّلتش.
class FinanceRepresentativeField extends StatelessWidget {
  const FinanceRepresentativeField({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.currentName,
  });

  final int selectedId;
  final ValueChanged<int> onChanged;
  final String? currentName;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContractLookupsBloc, ContractLookupsState>(
      builder: (context, state) {
        final options = [...financeRepresentativeOptions(state.data)];
        if (!options.any((r) => r.id == selectedId)) {
          options.add(
            LookupItem(
              id: selectedId,
              name: currentName ?? 'treasury_common.representative'.tr(),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(label: 'treasury_common.representative'.tr()),
            SizedBox(height: 6.h),
            DropdownButtonFormField<int>(
              key: ValueKey('finance-rep-${options.length}-$selectedId'),
              initialValue: selectedId,
              isExpanded: true,
              onChanged: (id) {
                if (id != null) onChanged(id);
              },
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.badge_outlined,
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
                helperText: state.status == Status.loading
                    ? 'common.loading'.tr()
                    : 'finance.representative_helper'.tr(),
                helperMaxLines: 2,
                helperStyle: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
              items: [
                for (final r in options)
                  DropdownMenuItem(
                    value: r.id,
                    child: Text(
                      r.name,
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
