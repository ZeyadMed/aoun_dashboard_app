import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../core/enum/status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// رسالة السيرفر لو الحفظ فشل جوه BottomSheet أو فورم (الـ SnackBar بيبقى
/// ورا الشيت). ("المبلغ المدخل أكبر من المستحق على المورد..." مثلاً).
class SheetErrorText<B extends StateStreamable<S>, S extends BaseState<Object?>>
    extends StatelessWidget {
  const SheetErrorText({super.key, this.hideWhen});

  /// حالات بتتعرض في مكان تاني (تحت حقل معيّن مثلاً).
  final bool Function(S state)? hideWhen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, S>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        if (state.status != Status.failure || (hideWhen?.call(state) ?? false)) {
          return const SizedBox.shrink();
        }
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
