import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// زرار "إضافة عميل". الشاشة بتعرضه بس مع صلاحية `Clients.FullAccess`.
///
/// الليستة بتتحدّث لوحدها بعد الإضافة عن طريق `ClientsChangeNotifier`.
class ClientsAddFab extends StatelessWidget {
  const ClientsAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'clients-add-fab',
      onPressed: () => context.push(AppRouter.clientCreate),
      backgroundColor: AppColors.mainAppColor,
      icon: Icon(Icons.person_add_alt_1, size: 20.sp, color: Colors.white),
      label: Text('clients.add'.tr(), style: AppTextTheme.buttonSmall),
    );
  }
}
