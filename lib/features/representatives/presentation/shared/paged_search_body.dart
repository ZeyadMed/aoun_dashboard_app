import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import 'logic/paged_search_bloc.dart';

/// محتوى أي ليستة [PagedSearchBloc] بكل حالاتها: تحميل، خطأ، فاضي
/// (عادي أو نتيجة بحث)، وبيانات مع تحميل الصفحات والسحب للتحديث.
class PagedSearchBody<B extends PagedSearchBloc<T>, T> extends StatelessWidget {
  const PagedSearchBody({
    super.key,
    required this.itemBuilder,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
    this.bottomPadding = 24,
    this.loadingHeight = 120,
    this.header,
  });

  /// عنصر بيتعرض فوق أول كارت وبيتحرك مع الـ scroll (كروت ملخص مثلاً).
  /// مش بيظهر في حالات التحميل الأول والخطأ والفاضي.
  final Widget? header;

  final Widget Function(BuildContext context, T item) itemBuilder;

  /// نصوص مترجمة جاهزة للحالة الفاضية من غير بحث.
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;

  /// مساحة تحت آخر عنصر (للـ FAB مثلاً) قبل التحجيم.
  final double bottomPadding;
  final double loadingHeight;

  Future<void> _refresh(B bloc) async {
    bloc.add(const LoadPageEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, PagedState<T>>(
      builder: (context, state) {
        final bloc = context.read<B>();
        final items = state.data?.data ?? <T>[];

        if (items.isEmpty) {
          return switch (state.status) {
            Status.initial || Status.loading => AppLoadingListView(
                height: loadingHeight,
              ),
            Status.failure => AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadPageEvent()),
              ),
            _ => RefreshIndicator(
                onRefresh: () => _refresh(bloc),
                child: _ScrollableEmpty(
                  searching: bloc.search.isNotEmpty,
                  title: emptyTitle,
                  subtitle: emptySubtitle,
                  icon: emptyIcon,
                ),
              ),
          };
        }

        final header = this.header;
        final offset = header == null ? 0 : 1;
        final showFooter = bloc.hasMore ||
            state.status == Status.isLoadingMore ||
            state.status == Status.isLoadingMoreFailure;

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              // مش بيعيد المحاولة لوحده بعد الفشل — المستخدم بيدوس الزرار.
              if (n.metrics.extentAfter < 400 &&
                  bloc.hasMore &&
                  state.status != Status.isLoadingMoreFailure) {
                bloc.add(const LoadMorePageEvent());
              }
              return false;
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsetsDirectional.only(
                start: context.contentHorizontalPadding(16.w),
                end: context.contentHorizontalPadding(16.w),
                top: 4.h,
                bottom: bottomPadding.h,
              ),
              itemCount: offset + items.length + (showFooter ? 1 : 0),
              separatorBuilder: (_, _) => SizedBox(height: 12.h),
              itemBuilder: (context, position) {
                if (header != null && position == 0) return header;
                final index = position - offset;
                if (index >= items.length) {
                  return LoadMoreIndicator(
                    failed: state.status == Status.isLoadingMoreFailure,
                    onRetry: () => bloc.add(const LoadMorePageEvent()),
                  );
                }
                return itemBuilder(context, items[index]);
              },
            ),
          ),
        );
      },
    );
  }
}

/// الحالة الفاضية جوه scroll، عشان السحب للتحديث يشتغل عليها.
class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty({
    required this.searching,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final bool searching;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: searching
              ? AppEmptyView(
                  title: 'representatives.empty_search_title'.tr(),
                  subtitle: 'representatives.empty_search_sub'.tr(),
                  icon: Icons.search_off,
                )
              : AppEmptyView(title: title, subtitle: subtitle, icon: icon),
        ),
      ),
    );
  }
}

/// حقل البحث فوق الليستة — الـ debounce في الـ bloc.
class PagedSearchToolbar<B extends PagedSearchBloc<Object?>>
    extends StatefulWidget {
  const PagedSearchToolbar({super.key, required this.hintText});

  /// نص مترجم جاهز.
  final String hintText;

  @override
  State<PagedSearchToolbar<B>> createState() => _PagedSearchToolbarState<B>();
}

class _PagedSearchToolbarState<B extends PagedSearchBloc<Object?>>
    extends State<PagedSearchToolbar<B>> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<B>();
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: context.contentHorizontalPadding(16.w),
        end: context.contentHorizontalPadding(16.w),
        top: 8.h,
        bottom: 12.h,
      ),
      child: AppSearchBar(
        controller: _controller,
        hintText: widget.hintText,
        onChanged: (value) => bloc.add(SearchPageEvent(value)),
        onClear: () {
          _controller.clear();
          bloc.add(const SearchPageEvent(''));
        },
      ),
    );
  }
}

/// رسالة لو التحديث فشل والليستة القديمة لسه ظاهرة.
class PagedSearchListener<B extends PagedSearchBloc<T>, T>
    extends StatelessWidget {
  const PagedSearchListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<B, PagedState<T>>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure &&
          (current.data?.data.isNotEmpty ?? false),
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
