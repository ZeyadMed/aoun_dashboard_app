import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/text_styles.dart';
import '../../../../../models/contract_details_model.dart';
import 'contract_details_menu.dart';

/// الـ AppBar الثابت فوق التفاصيل، بنفس شكل `CustomAppBar`.
///
/// [details] بيبقى `null` أثناء التحميل الأول أو الخطأ — ساعتها القايمة
/// مش بتظهر.
class ContractDetailsAppBar extends StatelessWidget {
  const ContractDetailsAppBar({super.key, this.details});

  final ContractDetails? details;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      centerTitle: true,
      backgroundColor: AppColors.bgPrimary,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.textPrimary,
      title: Text(
        'contracts.details_title'.tr(),
        style: TextStyles.darkBold20,
      ),
      actions: [
        if (details != null) ContractDetailsMenu(details: details!),
      ],
    );
  }
}
