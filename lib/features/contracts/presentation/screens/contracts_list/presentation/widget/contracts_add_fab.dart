import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/new_contract_sheet.dart';

/// "عقد جديد" — بيسأل الأول: من المخزن ولا مباشر.
///
/// الشاشة بتعرضه بس مع `Clients.FullAccess`، والليستة بتتحدّث لوحدها بعد
/// الحفظ عن طريق `ContractsChangeNotifier`.
class ContractsAddFab extends StatelessWidget {
  const ContractsAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'contracts-add-fab',
      onPressed: () => NewContractSheet.show(context),
      backgroundColor: AppColors.mainAppColor,
      icon: Icon(Icons.note_add_outlined, size: 20.sp, color: Colors.white),
      label: Text(
        'contracts.new_contract'.tr(),
        style: AppTextTheme.buttonSmall,
      ),
    );
  }
}
