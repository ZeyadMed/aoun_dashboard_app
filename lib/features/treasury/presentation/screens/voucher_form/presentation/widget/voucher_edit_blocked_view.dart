import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/treasury_widgets.dart';

/// السند مينفعش يتعدّل من هنا (`canEdit` = false، سند مجمّع، أو دور
/// المستخدم): السبب من `editHint`، و"فتح العقد" لسندات العقود.
class VoucherEditBlockedView extends StatelessWidget {
  const VoucherEditBlockedView({super.key, required this.voucher});

  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    final hint = voucher.editHint?.trim() ?? '';
    final contractId = voucher.referenceId;
    final showContract = voucher.referenceType.isContract && contractId != null;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet ? 600 : double.infinity,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16.h,
            children: [
              Icon(Icons.lock_outline, size: 48.sp, color: AppColors.textHint),
              TreasuryBanner.info(
                message: hint.isNotEmpty
                    ? hint
                    : 'treasury_common.edited_from_origin'.tr(),
              ),
              if (showContract)
                OutlinedButton.icon(
                  onPressed: () =>
                      context.push(AppRouter.contractDetailsPath(contractId)),
                  icon: Icon(Icons.description_outlined, size: 18.sp),
                  label: Text('treasury_common.open_contract'.tr()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
