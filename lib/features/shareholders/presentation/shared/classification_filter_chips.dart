import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../treasury/models/voucher_model.dart';
import '../../../treasury/presentation/screens/voucher_form/presentation/logic/capital_classifications_bloc.dart';

/// Chips الفلترة بالتصنيف ("الكل" + كل تصنيف) في سطر بيتسكرول بالعرض.
/// مش بتظهر لو مفيش تصنيفات.
///
/// محتاج [CapitalClassificationsBloc] فوق في الشجرة.
class ClassificationFilterChips extends StatelessWidget {
  const ClassificationFilterChips({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  final int? selectedId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CapitalClassificationsBloc, CapitalClassificationsState>(
      builder: (context, state) {
        final classifications = state.data ?? const <CapitalClassification>[];
        if (classifications.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 40.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'common.all'.tr(),
                selected: selectedId == null,
                onTap: () => onSelected(null),
              ),
              for (final c in classifications)
                _FilterChip(
                  label: c.name,
                  selected: selectedId == c.id,
                  onTap: () => onSelected(c.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Chip اختيار واحد — بتستخدمها فلاتر التصنيف والنوع.
class ShareholderChoiceChip extends StatelessWidget {
  const ShareholderChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  /// نص مترجم جاهز.
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.mainAppColor : AppColors.textSecondary;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 14.sp, color: color),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(
          color: color,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.mainLight,
      backgroundColor: AppColors.bgSecondary,
      side: BorderSide(
        color: selected ? AppColors.mainAppColor : AppColors.border,
      ),
      onSelected: (_) => onTap(),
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
      child: ShareholderChoiceChip(
        label: label,
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}
