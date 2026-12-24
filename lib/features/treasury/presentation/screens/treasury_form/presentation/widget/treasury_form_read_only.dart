import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/treasury_widgets.dart';

/// خزنة أرباح افتراضية (مش المفروض توصل هنا): بياناتها للعرض بس، من غير
/// حفظ.
class TreasuryFormReadOnly extends StatelessWidget {
  const TreasuryFormReadOnly({super.key, required this.treasury});

  final Treasury treasury;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet ? 600 : double.infinity,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16.h,
            children: [
              TreasuryBanner.info(message: 'treasuries.profits_read_only'.tr()),
              AppInfoCard(
                rows: [
                  AppInfoRowData(
                    Icons.account_balance_outlined,
                    'treasuries.name'.tr(),
                    treasury.name,
                  ),
                  AppInfoRowData(
                    Icons.category_outlined,
                    'treasuries.type'.tr(),
                    treasury.type.label,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
