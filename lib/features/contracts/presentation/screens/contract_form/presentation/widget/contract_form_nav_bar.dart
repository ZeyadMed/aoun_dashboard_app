import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/constant/app_breakpoints.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/contract_form_bloc.dart';

/// "السابق" و"التالي" تحت الفورم، وفي آخر خطوة "حفظ" بحالة تحميل.
class ContractFormNavBar extends StatelessWidget {
  const ContractFormNavBar({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.isEdit,
    required this.onBack,
    required this.onNext,
  });

  final bool isFirst;
  final bool isLast;
  final bool isEdit;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.isTablet
                    ? AppBreakpoints.maxContentWidth
                    : double.infinity,
              ),
              child: Row(
                children: [
                  if (!isFirst) ...[
                    Expanded(child: _BackButton(onPressed: onBack)),
                    SizedBox(width: 10.w),
                  ],
                  Expanded(flex: 2, child: _nextButton()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nextButton() {
    if (!isLast) {
      return AppSubmitButton(
        label: 'common.next'.tr(),
        icon: Icons.arrow_forward,
        onPressed: onNext,
      );
    }

    return BlocSelector<ContractFormBloc, ContractFormState, bool>(
      selector: (state) => state.status == Status.loading,
      builder: (context, loading) => AppSubmitButton(
        label: (isEdit ? 'contracts.save_changes' : 'contracts.save_contract')
            .tr(),
        icon: Icons.check,
        loading: loading,
        onPressed: onNext,
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, 52.h),
        side: const BorderSide(color: AppColors.borderDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
      child: Text(
        'common.back'.tr(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body2.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
