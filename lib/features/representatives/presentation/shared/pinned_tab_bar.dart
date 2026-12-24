import 'package:flutter/material.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// تبويبات بتفضل ظاهرة فوق وإنت بتعمل scroll، جوه `CustomScrollView`.
///
/// التبويب بيغيّر المحتوى اللي تحت بس (مش `TabBarView`)، فمحتاجة
/// `DefaultTabController` فوقها.
class PinnedTabBar extends StatelessWidget {
  const PinnedTabBar({super.key, required this.tabs, required this.onChanged});

  /// نصوص مترجمة جاهزة.
  final List<String> tabs;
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
          tabs: [for (final t in tabs) Tab(text: t)],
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
