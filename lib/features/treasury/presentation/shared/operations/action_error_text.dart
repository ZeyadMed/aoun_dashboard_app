import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/enum/status.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../logic/treasury_actions_bloc.dart';

/// رسالة السيرفر لو الحفظ فشل — جوه فورم الشيت (الـ SnackBar بيبقى وراه).
/// محتاج [TreasuryActionsBloc] فوق في الشجرة.
class TreasuryActionErrorText extends StatelessWidget {
  const TreasuryActionErrorText({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuryActionsBloc, TreasuryActionsState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        if (state.status != Status.failure) return const SizedBox.shrink();
        return Text(
          state.errorMessage ?? 'common.error'.tr(),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(color: AppColors.error),
        );
      },
    );
  }
}

/// زرار الحفظ بحالة التحميل من [TreasuryActionsBloc].
class TreasuryActionSubmitButton extends StatelessWidget {
  const TreasuryActionSubmitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuryActionsBloc, TreasuryActionsState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) => AppSubmitButton(
        label: 'common.save'.tr(),
        loading:
            state.status == Status.loading || state.status == Status.success,
        onPressed: onPressed,
      ),
    );
  }
}
