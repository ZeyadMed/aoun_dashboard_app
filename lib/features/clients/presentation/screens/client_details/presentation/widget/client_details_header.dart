import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/client_details_model.dart';
import '../../../../shared/client_avatar.dart';
import '../../../../shared/client_badges.dart';
import '../../../../shared/client_contact_actions.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// الصورة والاسم والكود، وأزرار التواصل السريعة.
class ClientDetailsHeader extends StatelessWidget {
  const ClientDetailsHeader({super.key, required this.client});

  final ClientDetails client;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 8.h, horizontal, 0),
      child: Opacity(
        opacity: client.isActive ? 1 : 0.75,
        child: Column(
          children: [
            ClientAvatar(
              name: client.fullName,
              imageUrl: client.imageUrl,
              size: 84,
            ),
            SizedBox(height: 10.h),
            Text(
              client.fullName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.h3,
            ),
            SizedBox(height: 6.h),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6.w,
              runSpacing: 4.h,
              children: [
                if (client.clientCode != null)
                  AppChip(
                    label: client.clientCode!,
                    color: AppColors.mainAppColor,
                    background: AppColors.mainLight,
                    icon: Icons.tag,
                  ),
                if (!client.isActive) const ClientInactiveBadge(),
              ],
            ),
            SizedBox(height: 14.h),
            ClientContactActions(
              phoneNumber: client.phoneNumber,
              whatsappNumber: client.whatsappNumber,
              address: client.address,
              size: 44,
              onUnavailable: () =>
                  AppSnack.error(context, 'common.app_not_installed'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
