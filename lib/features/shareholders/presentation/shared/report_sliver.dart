import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/widgets/widgets.dart';

/// محتوى ليستة صفحات جوه `CustomScrollView` بكل حالاتها: تحميل، خطأ،
/// فاضي، والعناصر مع مؤشر الصفحة الجاية.
///
/// [rows] = العناصر (أو عناوين الشهور + العناصر)، و[hasMore] بيظهر مؤشر
/// تحت. التحميل نفسه بيتطلب من الـ `NotificationListener` بتاع الشاشة.
class ReportSliver extends StatelessWidget {
  const ReportSliver({
    super.key,
    required this.status,
    required this.itemCount,
    required this.itemBuilder,
    required this.hasMore,
    required this.onRetry,
    required this.onLoadMore,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
    this.errorMessage,
    this.spacing = 10,
  });

  final Status status;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool hasMore;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  /// نصوص مترجمة جاهزة.
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
  final String? errorMessage;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) {
      return SliverToBoxAdapter(
        child: switch (status) {
          Status.initial || Status.loading => Padding(
            padding: EdgeInsets.symmetric(vertical: 40.h),
            child: const Center(child: CircularProgressIndicator.adaptive()),
          ),
          Status.failure => AppErrorView(
            message: errorMessage ?? 'common.error'.tr(),
            onRetry: onRetry,
          ),
          _ => AppEmptyView(
            title: emptyTitle,
            subtitle: emptySubtitle,
            icon: emptyIcon,
          ),
        },
      );
    }

    final showFooter =
        hasMore ||
        status == Status.isLoadingMore ||
        status == Status.isLoadingMoreFailure;

    return SliverList.separated(
      itemCount: itemCount + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => SizedBox(height: spacing.h),
      itemBuilder: (context, index) {
        if (index >= itemCount) {
          return LoadMoreIndicator(
            failed: status == Status.isLoadingMoreFailure,
            onRetry: onLoadMore,
          );
        }
        return itemBuilder(context, index);
      },
    );
  }
}

/// بيطلب الصفحة الجاية لما المستخدم يقرّب من آخر الليستة.
///
/// مش بيعيد المحاولة لوحده بعد الفشل — المستخدم بيدوس الزرار.
bool loadMoreOnScroll(
  ScrollNotification notification, {
  required bool hasMore,
  required Status status,
  required VoidCallback loadMore,
}) {
  if (notification.metrics.extentAfter < 400 &&
      hasMore &&
      status != Status.isLoadingMoreFailure &&
      status != Status.isLoadingMore &&
      status != Status.loading) {
    loadMore();
  }
  return false;
}
