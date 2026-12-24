import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/text_styles.dart';
import '../../../../../models/client_details_model.dart';
import 'client_details_menu.dart';

/// الـ AppBar الثابت فوق شاشة التفاصيل، بنفس شكل `CustomAppBar`.
///
/// [client] بيبقى `null` أثناء التحميل الأول أو الخطأ — ساعتها القايمة
/// مش بتظهر.
class ClientDetailsAppBar extends StatelessWidget {
  const ClientDetailsAppBar({super.key, this.client});

  final ClientDetails? client;

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageClients;

    return SliverAppBar(
      pinned: true,
      centerTitle: true,
      backgroundColor: AppColors.bgPrimary,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.textPrimary,
      title: Text(
        'clients.details_title'.tr(),
        style: TextStyles.darkBold20,
      ),
      actions: [
        if (client != null && canManage) ClientDetailsMenu(client: client!),
      ],
    );
  }
}
