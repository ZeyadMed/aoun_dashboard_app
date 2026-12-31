// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter، فبنخفيها من هنا.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/client_avatar.dart';
import '../../../../shared/client_contact_actions.dart';
import '../../data/blacklist_model_request.dart';
import 'blacklist_contract_tile.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// كارت عميل متعثر — بيفتح على عقوده المتأخرة.
class BlacklistCard extends StatelessWidget {
  const BlacklistCard({super.key, required this.client, this.onUnavailable});

  final BlacklistClient client;
  final VoidCallback? onUnavailable;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14.r),
      side: BorderSide(color: AppColors.border),
    );

    return Material(
      color: AppColors.bgSecondary,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        // مفتاح ثابت عشان حالة الفتح متتلخبطش لما الليستة تتحدّث.
        key: PageStorageKey('blacklist-${client.id}'),
        shape: shape,
        collapsedShape: shape,
        tilePadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        childrenPadding: EdgeInsetsDirectional.fromSTEB(12.w, 0, 12.w, 12.h),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        title: _Summary(client: client),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ClientContactActions(
              phoneNumber: client.phoneNumber,
              size: 34,
              onUnavailable: onUnavailable,
            ),
          ),
        ),
        children: [
          Column(
            spacing: 8.h,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final contract in client.contracts)
                BlacklistContractTile(contract: contract),
            ],
          ),
        ],
      ),
    );
  }
}

/// الاسم والكود والتليفون، وإجمالي المتأخر بالأحمر.
class _Summary extends StatelessWidget {
  const _Summary({required this.client});

  final BlacklistClient client;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClientAvatar(name: client.fullName, size: 44),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                client.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.h4,
              ),
              SizedBox(height: 2.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (client.clientCode != null)
                    AppChip(
                      label: client.clientCode!,
                      color: AppColors.mainAppColor,
                      background: AppColors.mainLight,
                    ),
                  Text(
                    AppFormat.phone(client.phoneNumber),
                    textDirection: TextDirection.ltr,
                    style: AppTextTheme.caption,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  AppFormat.money(client.totalOverdueAmount),
                  style: AppTextTheme.h2.copyWith(color: AppColors.error),
                ),
              ),
              Text(
                'clients.blacklist_summary'.tr(
                  namedArgs: {
                    'installments': '${client.totalOverdueInstallments}',
                    'contracts': '${client.totalOverdueContracts}',
                  },
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
