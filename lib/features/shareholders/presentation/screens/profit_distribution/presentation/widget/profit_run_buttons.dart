import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../shared/logic/profit_actions_bloc.dart';
import '../logic/profit_preview_bloc.dart';
import 'profit_run_dialog.dart';

/// زرارين ثابتين تحت: "تسوية الأرباح" و"إضافة الكل لرأس المال". مقفولين لو
/// مفيش أرباح أو الطلب شغال.
class ProfitRunButtons extends StatelessWidget {
  const ProfitRunButtons({super.key});

  Future<void> _run(
    BuildContext context,
    ProfitRunKind kind,
    ProfitSettlementPreview preview,
  ) async {
    final actions = context.read<ProfitActionsBloc>();
    final request = await ProfitRunDialog.show(
      context,
      kind: kind,
      preview: preview,
    );
    if (request != null) actions.add(RunProfitEvent(kind, request));
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canEditShareholders) {
      return const SizedBox.shrink();
    }
    final preview = context.select<ProfitPreviewBloc, ProfitSettlementPreview?>(
      (b) => b.state.data,
    );
    final running = context.select<ProfitActionsBloc, ProfitRunKind?>(
      (b) =>
          b.state.status == Status.loading || b.state.status == Status.success
          ? b.state.data
          : null,
    );
    final busy = context.select<ProfitActionsBloc, bool>(
      (b) =>
          b.state.status == Status.loading || b.state.status == Status.success,
    );
    final enabled = preview != null && preview.hasProfits && !busy;

    Widget button(ProfitRunKind kind) {
      final settle = kind == ProfitRunKind.settlement;
      final color = settle ? AppColors.mainAppColor : AppColors.violet;
      return Expanded(
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            minimumSize: Size.fromHeight(46.h),
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          onPressed: enabled ? () => _run(context, kind, preview) : null,
          icon: busy && running == kind
              ? SizedBox.square(
                  dimension: 16.sp,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.whiteColor,
                  ),
                )
              : Icon(
                  settle ? Icons.payments_outlined : Icons.star_rounded,
                  size: 18.sp,
                ),
          label: Text(
            (settle
                    ? 'shareholders.settle_profits'
                    : 'shareholders.capitalize_all')
                .tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.buttonSmall,
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.contentHorizontalPadding(16.w),
          vertical: 10.h,
        ),
        decoration: const BoxDecoration(
          color: AppColors.bgSecondary,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          spacing: 10.w,
          children: [
            button(ProfitRunKind.settlement),
            button(ProfitRunKind.capitalization),
          ],
        ),
      ),
    );
  }
}
