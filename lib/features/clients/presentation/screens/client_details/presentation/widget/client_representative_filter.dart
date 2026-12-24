import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/client_details_model_request.dart';
import '../logic/client_contracts_bloc.dart';

/// فلتر عقود العميل بالمندوب — للأدمن بس.
///
/// "الكل" | "عقود الإدارة" | كل مندوب ظهر في العقود المحمّلة.
class ClientRepresentativeFilter extends StatelessWidget {
  const ClientRepresentativeFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientContractsBloc, ClientContractsState>(
      builder: (context, state) {
        final bloc = context.read<ClientContractsBloc>();
        final selected = bloc.params.representativeId;
        final representatives = bloc.representatives;

        void select(int? id) =>
            bloc.add(FilterContractsByRepresentativeEvent(representativeId: id));

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: 'common.all'.tr(),
                selected: selected == null,
                onTap: () => select(null),
              ),
              _FilterChip(
                label: 'clients.management_contracts'.tr(),
                selected:
                    selected == ClientContractsParams.managementRepresentativeId,
                onTap: () =>
                    select(ClientContractsParams.managementRepresentativeId),
              ),
              for (final entry in representatives.entries)
                _FilterChip(
                  label: entry.value,
                  selected: selected == entry.key,
                  onTap: () => select(entry.key),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 8.w),
      child: ChoiceChip(
        label: Text(
          label,
          style: AppTextTheme.caption.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.mainAppColor,
        backgroundColor: AppColors.bgSecondary,
        side: BorderSide(
          color: selected ? AppColors.mainAppColor : AppColors.border,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
      ),
    );
  }
}
