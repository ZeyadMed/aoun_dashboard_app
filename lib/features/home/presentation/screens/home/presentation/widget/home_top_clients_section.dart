import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../../clients/presentation/shared/client_badges.dart';
import '../../../../../models/top_client_model.dart';
import '../../../../shared/home_badges.dart';
import '../logic/home_blocs.dart';
import 'home_section_frame.dart';

/// القسم 3: أفضل 5 عملاء هذا الشهر. الضغط على العميل بيفتح تفاصيله.
class HomeTopClientsSection extends StatelessWidget {
  const HomeTopClientsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeSectionBuilder<HomeTopClientsBloc, List<TopClient>>(
      header: HomeSectionHeader(title: 'home.top_clients.title'.tr()),
      loading: const HomeShimmerBox(height: 260),
      builder: (context, clients) {
        if (clients.isEmpty) {
          return HomeCard(
            child: HomeSectionEmpty(
              icon: Icons.emoji_events_outlined,
              title: 'home.top_clients.empty'.tr(),
            ),
          );
        }

        final canOpen = getIt<PermissionsService>().canViewClients;
        return HomeCard(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Column(
            children: [
              for (var i = 0; i < clients.length; i++) ...[
                _TopClientTile(
                  rank: i + 1,
                  client: clients[i],
                  onTap: canOpen
                      ? () => context.push(
                            AppRouter.clientDetailsPath(clients[i].clientId),
                          )
                      : null,
                ),
                if (i < clients.length - 1)
                  Divider(height: 1, indent: 14.w, endIndent: 14.w),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TopClientTile extends StatelessWidget {
  const _TopClientTile({
    required this.rank,
    required this.client,
    this.onTap,
  });

  final int rank;
  final TopClient client;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        child: Row(
          children: [
            SizedBox(
              width: 20.w,
              child: Text(
                '$rank',
                textAlign: TextAlign.center,
                style: AppTextTheme.h4.copyWith(
                  color: rank == 1
                      ? AppColors.secondaryColor
                      : AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            ClientAvatar(name: client.clientName, size: 40),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    client.clientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body2.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Wrap(
                    spacing: 6.w,
                    runSpacing: 4.h,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ClientRatingBadge(rating: client.rating),
                      TopClientStatusChip(
                        status: client.status,
                        label: client.statusText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 110.w),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  AppFormat.money(client.amount),
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.mainAppColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
