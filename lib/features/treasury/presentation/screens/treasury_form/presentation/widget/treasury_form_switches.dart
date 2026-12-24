import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import 'treasury_form_controller.dart';

/// Switch "مفعّلة" و Switch "تظهر لكل المناديب".
class TreasuryFormSwitches extends StatelessWidget {
  const TreasuryFormSwitches({super.key, required this.controller});

  final TreasuryFormController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SwitchTile(
            value: controller.isActive,
            onChanged: (v) => controller.isActive = v,
            title: 'treasuries.is_active'.tr(),
            subtitle: 'treasuries.is_active_hint'.tr(),
          ),
          Divider(height: 8.h, color: AppColors.border),
          _SwitchTile(
            value: controller.shared,
            onChanged: (v) => controller.shared = v,
            title: 'treasury_common.shared'.tr(),
            subtitle: 'treasuries.shared_hint'.tr(),
          ),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.value,
    required this.onChanged,
    required this.title,
    required this.subtitle,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    // الـ ListTile بيرسم الـ ink على أقرب Material، والقسم اللي فوقه ملوّن.
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile.adaptive(
        value: value,
        onChanged: onChanged,
        contentPadding: EdgeInsets.zero,
        dense: true,
        activeTrackColor: AppColors.mainAppColor,
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
        ),
      ),
    );
  }
}
