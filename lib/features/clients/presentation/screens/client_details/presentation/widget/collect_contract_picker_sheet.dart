import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/client_details_model_request.dart';

/// العميل عنده أكتر من عقد نشط: يختار العقد اللي هيحصّل منه الأول.
abstract final class CollectContractPickerSheet {
  const CollectContractPickerSheet._();

  /// بترجع العقد المختار، و`null` لو المستخدم قفلها.
  static Future<ClientContract?> show(
    BuildContext context, {
    required List<ClientContract> contracts,
  }) {
    return showModalBottomSheet<ClientContract>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: sheetContext.screenHeight * 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSheetHeader(
              title: 'installments.pick_contract.title'.tr(),
              subtitle: 'installments.pick_contract.subtitle'.tr(),
            ),
            Flexible(
              child: SafeArea(
                top: false,
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                  itemCount: contracts.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (_, index) => _ContractTile(
                    contract: contracts[index],
                    onTap: () =>
                        Navigator.of(sheetContext).pop(contracts[index]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractTile extends StatelessWidget {
  const _ContractTile({required this.contract, required this.onTap});

  final ClientContract contract;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final number =
        'clients.contract_no'.tr(namedArgs: {'id': '${contract.id}'});

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: const BoxDecoration(
                  color: AppColors.mainLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.description_outlined,
                  size: 20.sp,
                  color: AppColors.mainAppColor,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contract.productNames ?? number,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      [
                        if (contract.productNames != null) number,
                        AppFormat.date(contract.dateOfSale),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    'installments.pick_contract.remaining'.tr(
                      namedArgs: {
                        'amount': AppFormat.money(contract.remainingAmount),
                      },
                    ),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
