// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter، فبنخفيها من هنا.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';

/// رقم العقد وحالته ونوعه، والعميل (بيفتح تفاصيله)، وتاريخ البيع والمندوب.
class ContractDetailsHeader extends StatelessWidget {
  const ContractDetailsHeader({super.key, required this.details});

  final ContractDetails details;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);
    final contract = details.contract;
    final representative = details.isManagement
        ? 'contracts.management'.tr()
        : details.representative!.fullName;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 4.h, horizontal, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'contracts.contract_no'
                      .tr(namedArgs: {'id': '${details.id}'}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.h3,
                ),
              ),
              SizedBox(width: 8.w),
              ContractStatusChip(status: contract.status),
            ],
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 4.h,
            children: [
              PaymentTypeChip(type: contract.paymentType),
              if (contract.isDirectContract) const DirectContractChip(),
            ],
          ),
          SizedBox(height: 12.h),
          _ClientTile(client: details.client),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 16.w,
            runSpacing: 6.h,
            children: [
              _Meta(
                icon: Icons.event_outlined,
                text: AppFormat.date(contract.dateOfSale),
              ),
              _Meta(icon: Icons.person_outline, text: representative),
            ],
          ),
        ],
      ),
    );
  }
}

/// اسم العميل وتليفونه — الضغط بيفتح تفاصيل العميل.
class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.client});

  final ContractParty client;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: client.id == 0
            ? null
            : () => context.push(AppRouter.clientDetailsPath(client.id)),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.mainLight,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  AppFormat.initial(client.fullName),
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.mainAppColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (client.phoneNumber.isNotEmpty)
                      Text(
                        AppFormat.phone(client.phoneNumber),
                        maxLines: 1,
                        textDirection: TextDirection.ltr,
                        style: AppTextTheme.caption,
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 22.sp,
                color: AppColors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: AppColors.textHint),
        SizedBox(width: 4.w),
        // `ConstrainedBox` عشان اسم مندوب طويل ميعملش overflow جوه الـ Wrap.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 220.w),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        ),
      ],
    );
  }
}
