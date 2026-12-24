import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import 'treasuries_total_card.dart';
import 'treasury_card.dart';

/// محتوى الليستة: تحميل / خطأ / فاضية / إجمالي الأرصدة والكروت، والسحب
/// للتحديث في كل الحالات.
class TreasuriesListBody extends StatelessWidget {
  const TreasuriesListBody({super.key, this.bottomPadding = 24});

  /// مساحة تحت آخر كارت عشان الـ FAB ميغطيهوش.
  final double bottomPadding;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<TreasuriesBloc>()
      ..add(const LoadTreasuriesEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuriesBloc, TreasuriesState>(
      builder: (context, state) {
        final list = state.data;

        if (list == null) {
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<TreasuriesBloc>().add(
                const LoadTreasuriesEvent(),
              ),
            );
          }
          return const AppLoadingListView(height: 110);
        }

        final horizontal = context.contentHorizontalPadding(16.w);

        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: list.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: AppEmptyView(
                        title: 'treasuries.empty_title'.tr(),
                        subtitle: 'treasuries.empty_sub'.tr(),
                        icon: Icons.account_balance_outlined,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsetsDirectional.fromSTEB(
                    horizontal,
                    12.h,
                    horizontal,
                    bottomPadding.h,
                  ),
                  // أول عنصر كارت الإجمالي.
                  itemCount: list.length + 1,
                  separatorBuilder: (_, index) =>
                      SizedBox(height: index == 0 ? 16.h : 10.h),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return TreasuriesTotalCard(treasuries: list);
                    }
                    final treasury = list[index - 1];
                    return TreasuryCard(
                      treasury: treasury,
                      onTap: () => context.push(
                        AppRouter.treasuryDetailsPath(treasury.id),
                        extra: treasury,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
