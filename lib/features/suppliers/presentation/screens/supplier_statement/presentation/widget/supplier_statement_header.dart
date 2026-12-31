import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../../clients/presentation/shared/client_contact_actions.dart';
import '../../../../../models/supplier_model.dart';

/// بيانات المورد: الاسم والموبايل والعنوان، وأزرار اتصال وواتساب.
class SupplierStatementHeader extends StatelessWidget {
  const SupplierStatementHeader({super.key, required this.supplier});

  final Supplier supplier;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClientAvatar(name: supplier.fullName, size: 52),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  supplier.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1.copyWith(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 2.h),
                Text(
                  AppFormat.phone(supplier.phoneNumber),
                  maxLines: 1,
                  textDirection: TextDirection.ltr,
                  style: AppTextTheme.caption,
                ),
                if (supplier.address.isNotEmpty)
                  Text(
                    supplier.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          ClientContactActions(
            phoneNumber: supplier.phoneNumber,
            onUnavailable: () =>
                AppSnack.error(context, 'common.app_not_installed'.tr()),
          ),
        ],
      ),
    );
  }
}
