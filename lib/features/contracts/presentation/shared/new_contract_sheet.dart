import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/contract_client_ref.dart';

/// اختيار نوع العقد الجديد: من المخزن أو مباشر، وبعدها بيفتح الفورم.
///
/// [client] لو موجود بيتحدد في الفورم مسبقاً (من شاشة العميل).
abstract final class NewContractSheet {
  const NewContractSheet._();

  static Future<void> show(
    BuildContext context, {
    ContractClientRef? client,
  }) async {
    final direct = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSheetHandle(),
            SizedBox(height: 14.h),
            Text('contracts.new_contract'.tr(), style: AppTextTheme.h4),
            SizedBox(height: 14.h),
            _TypeOption(
              icon: Icons.warehouse_outlined,
              title: 'contracts.type_warehouse'.tr(),
              subtitle: 'contracts.type_warehouse_sub'.tr(),
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
            SizedBox(height: 10.h),
            _TypeOption(
              icon: Icons.local_shipping_outlined,
              title: 'contracts.type_direct'.tr(),
              subtitle: 'contracts.type_direct_sub'.tr(),
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
          ],
        ),
      ),
    );

    if (direct == null || !context.mounted) return;

    await context.push(
      AppRouter.contractCreatePath(clientId: client?.id, direct: direct),
      extra: client,
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: const BoxDecoration(
                  color: AppColors.mainLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 22.sp, color: AppColors.mainAppColor),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
