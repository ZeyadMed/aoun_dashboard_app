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

/// Dropdown المندوب (اختياري) — بيظهر بس لو النوع "مندوب"، من
/// `representatives/lookup`. "الإدارة" (id = 0) مش بتظهر هنا لأن خزنة
/// المندوب بتتربط بمندوب حقيقي، وأول خيار "بدون مندوب".
class TreasuryRepresentativeField extends StatelessWidget {
  const TreasuryRepresentativeField({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.initialName,
  });

  final int? selectedId;
  final ValueChanged<int?> onChanged;

  /// اسم المندوب الحالي (في التعديل) — بيفضل ظاهر لو مش في الـ lookup.
  final String? initialName;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContractLookupsBloc, ContractLookupsState>(
      builder: (context, state) {
        final bloc = context.read<ContractLookupsBloc>();
        final options = [
          ...?state.data?.representatives.where((r) => r.id != 0),
        ];
        final id = selectedId;
        if (id != null &&
            id != 0 &&
            !options.any((r) => r.id == id) &&
            (initialName?.isNotEmpty ?? false)) {
          options.insert(0, LookupItem(id: id, name: initialName!));
        }
        final failed = bloc.failedTypes.contains(LookupType.representatives);
        final loading = state.status == Status.loading && options.isEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(label: 'treasury_common.representative'.tr()),
            SizedBox(height: 6.h),
            DropdownButtonFormField<int?>(
              // بيتبني من جديد لما القايمة توصل عشان القيمة المختارة تظهر.
              key: ValueKey('treasury-rep-${options.length}'),
              initialValue: options.any((r) => r.id == id) ? id : null,
              isExpanded: true,
              onChanged: onChanged,
              hint: Text(
                loading
                    ? 'common.loading'.tr()
                    : 'treasuries.choose_representative'.tr(),
                style: AppTextTheme.caption,
              ),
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
              ),
              items: [
                DropdownMenuItem<int?>(
                  child: Text(
                    'treasuries.no_representative'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                for (final rep in options)
                  DropdownMenuItem<int?>(
                    value: rep.id,
                    child: Text(
                      rep.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2,
                    ),
                  ),
              ],
            ),
            if (failed)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => bloc.add(
                    const LoadContractLookupsEvent({
                      LookupType.representatives,
                    }, refresh: true),
                  ),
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
