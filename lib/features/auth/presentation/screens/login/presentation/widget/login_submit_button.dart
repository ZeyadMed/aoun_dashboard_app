import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/common_widget/loading_button.dart';
import '../../../../../models/auth_session.dart';
import '../logic/login_bloc.dart';

/// زرار الدخول — بيتقفل وقت الإرسال عشان ميتبعتش مرتين.
class LoginSubmitButton extends StatelessWidget {
  const LoginSubmitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, BaseState<AuthSession>>(
      builder: (context, state) {
        final loading = state.status == Status.loading;

        return ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.mainAppColor,
            disabledBackgroundColor: AppColors.mainAppColor,
            minimumSize: Size(double.infinity, 52.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          child: loading
              ? const LoadingButton(color: Colors.white)
              : Text(
                  'auth.submit'.tr(),
                  style: AppTextTheme.button,
                ),
        );
      },
    );
  }
}
