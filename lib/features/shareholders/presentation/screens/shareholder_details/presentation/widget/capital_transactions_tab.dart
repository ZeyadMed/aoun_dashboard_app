import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../models/capital_transaction_model.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/classification_filter_chips.dart';
import '../../../../shared/report_sliver.dart';
import '../logic/capital_transactions_bloc.dart';
import 'capital_transaction_tile.dart';

/// تبويب حركات رأس المال: Chips التصنيف فوق، والحركات (الأحدث الأول).
class CapitalTransactionsTab extends StatelessWidget {
  const CapitalTransactionsTab({super.key, required this.shareholder});

  final Shareholder shareholder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CapitalTransactionsBloc, PagedState<CapitalTransaction>>(
      builder: (context, state) {
        final bloc = context.read<CapitalTransactionsBloc>();
        final items = state.data?.data ?? const <CapitalTransaction>[];

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: ClassificationFilterChips(
                  selectedId: bloc.classificationId,
                  onSelected: (id) =>
                      bloc.add(FilterCapitalTransactionsEvent(id)),
                ),
              ),
            ),
            ReportSliver(
              status: state.status,
              errorMessage: state.errorMessage,
              itemCount: items.length,
              hasMore: bloc.hasMore,
              onRetry: () => bloc.add(const LoadPageEvent()),
              onLoadMore: () => bloc.add(const LoadMorePageEvent()),
              emptyTitle: 'shareholders.no_movements_title'.tr(),
              emptySubtitle: 'shareholders.no_movements_sub'.tr(),
              emptyIcon: Icons.swap_vert_rounded,
              itemBuilder: (context, index) => CapitalTransactionTile(
                transaction: items[index],
                shareholder: shareholder,
              ),
            ),
          ],
        );
      },
    );
  }
}
