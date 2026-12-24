import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/pinned_tab_bar.dart';
import '../logic/supplier_statement_bloc.dart';
import 'statement_invoices_tab.dart';
import 'statement_payments_tab.dart';
import 'supplier_statement_actions.dart';
import 'supplier_statement_app_bar.dart';
import 'supplier_statement_filters.dart';
import 'supplier_statement_header.dart';
import 'supplier_statement_kpis.dart';

/// `CustomScrollView` واحد: بيانات المورد، والفلاتر، والكروت، والأزرار،
/// والتبويبين (الفواتير / المدفوعات المباشرة).
class SupplierStatementBody extends StatelessWidget {
  const SupplierStatementBody({
    super.key,
    required this.tab,
    required this.onTabChanged,
  });

  final int tab;
  final ValueChanged<int> onTabChanged;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<SupplierStatementBloc>()
      ..add(const LoadSupplierStatementEvent(silent: true));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupplierStatementBloc, SupplierStatementState>(
      builder: (context, state) {
        final statement = state.data;

        if (statement == null) {
          return CustomScrollView(
            slivers: [
              const SupplierStatementAppBar(),
              SliverFillRemaining(
                hasScrollBody: false,
                child: state.status == Status.failure
                    ? AppErrorView(
                        message: state.errorMessage ?? 'common.error'.tr(),
                        onRetry: () => context
                            .read<SupplierStatementBloc>()
                            .add(const LoadSupplierStatementEvent()),
                      )
                    : const Center(child: CircularProgressIndicator.adaptive()),
              ),
            ],
          );
        }

        final padding = EdgeInsets.symmetric(
          horizontal: context.contentHorizontalPadding(16.w),
        );

        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          edgeOffset: MediaQuery.of(context).padding.top + kToolbarHeight,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SupplierStatementAppBar(supplier: statement.supplier),
              SliverPadding(
                padding: padding.copyWith(top: 8.h, bottom: 12.h),
                sliver: SliverList.list(
                  children: [
                    SupplierStatementHeader(supplier: statement.supplier),
                    SizedBox(height: 12.h),
                    const SupplierStatementFilters(),
                    SizedBox(height: 12.h),
                    SupplierStatementKpis(summary: statement.summary),
                    SizedBox(height: 12.h),
                    SupplierStatementActions(statement: statement),
                  ],
                ),
              ),
              PinnedTabBar(
                onChanged: onTabChanged,
                tabs: [
                  'suppliers.tab_invoices'.tr(
                    namedArgs: {'n': '${statement.invoices.length}'},
                  ),
                  'suppliers.tab_payments'.tr(
                    namedArgs: {'n': '${statement.payments.length}'},
                  ),
                ],
              ),
              SliverPadding(
                padding: padding.copyWith(top: 12.h, bottom: 32.h),
                sliver: tab == 0
                    ? StatementInvoicesTab(invoices: statement.invoices)
                    : StatementPaymentsTab(statement: statement),
              ),
            ],
          ),
        );
      },
    );
  }
}
