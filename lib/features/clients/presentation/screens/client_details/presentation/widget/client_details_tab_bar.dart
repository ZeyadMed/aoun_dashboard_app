import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// التبويبات (البيانات / العقود) — بتفضل ظاهرة فوق وإنت بتعمل scroll.
///
/// الشاشة `CustomScrollView` واحدة (مش `NestedScrollView` + `TabBarView`)،
/// فالتبويب بيغيّر المحتوى اللي تحت بس، والسحب بين التبويبات مش متاح.
class ClientDetailsTabBar extends StatelessWidget {
  const ClientDetailsTabBar({super.key, required this.onChanged});

  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _TabBarDelegate(
        horizontalPadding: context.contentHorizontalPadding(0),
        tabBar: TabBar(
          onTap: onChanged,
          labelStyle: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
          unselectedLabelStyle: AppTextTheme.body2,
          labelColor: AppColors.mainAppColor,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.mainAppColor,
          indicatorSize: TabBarIndicatorSize.label,
          dividerColor: AppColors.border,
          tabs: [
            Tab(text: 'clients.tab_info'.tr()),
            Tab(text: 'clients.tab_contracts'.tr()),
          ],
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarDelegate({
    required this.tabBar,
    required this.horizontalPadding,
  });

  final TabBar tabBar;
  final double horizontalPadding;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.bgPrimary,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar ||
      oldDelegate.horizontalPadding != horizontalPadding;
}

