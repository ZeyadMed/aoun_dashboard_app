import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/contract_details_bloc.dart';
import 'contract_details_app_bar.dart';
import 'contract_details_header.dart';
import 'contract_details_tab_bar.dart';
import 'contract_info_tab.dart';
import 'contract_installments_tab.dart';
import 'contract_items_tab.dart';
import 'contract_payments_tab.dart';
import 'contract_summary_card.dart';
import 'next_installment_card.dart';

/// رقم كل تبويب.
abstract final class ContractDetailsTabs {
  const ContractDetailsTabs._();

  static const int installments = 0;
  static const int payments = 1;
  static const int items = 2;
  static const int info = 3;

  static const int count = 4;
}

/// محتوى الشاشة: `CustomScrollView` واحد فيه الهيدر والملخص والتبويبات،
/// والمحتوى تحت بيتغيّر حسب [tab].
class ContractDetailsBody extends StatelessWidget {
  const ContractDetailsBody({
    super.key,
    required this.contractId,
    required this.tab,
    required this.onTabChanged,
  });

  final int contractId;
  final int tab;
  final ValueChanged<int> onTabChanged;

  /// بيستنى التحميل عشان مؤشر السحب يختفي في الوقت الصح.
  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ContractDetailsBloc>()
      ..add(LoadContractDetailsEvent(contractId, silent: true));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContractDetailsBloc, ContractDetailsState>(
      builder: (context, state) {
        final details = state.data;

        // أول تحميل أو فشل قبل ما أي بيانات توصل.
        if (details == null) {
          return CustomScrollView(
            slivers: [
              const ContractDetailsAppBar(),
              SliverFillRemaining(
                hasScrollBody: false,
                child: state.status == Status.failure
                    ? AppErrorView(
                        message: state.errorMessage ?? 'common.error'.tr(),
                        onRetry: () => context
                            .read<ContractDetailsBloc>()
                            .add(LoadContractDetailsEvent(contractId)),
                      )
                    : const Center(child: CircularProgressIndicator.adaptive()),
              ),
            ],
          );
        }

        final next = details.nextInstallment;
        final showNext =
            next != null && details.contract.status == ContractStatus.active;

        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          // المؤشر يظهر تحت الـ AppBar الثابت مش وراه.
          edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              ContractDetailsAppBar(details: details),
              SliverToBoxAdapter(
                child: ContractDetailsHeader(details: details),
              ),
              SliverToBoxAdapter(
                child: ContractSummaryCard(summary: details.summary),
              ),
              if (showNext)
                SliverToBoxAdapter(
                  child: NextInstallmentCard(
                    contractId: details.id,
                    installment: next,
                  ),
                ),
              ContractDetailsTabBar(onChanged: onTabChanged),
              switch (tab) {
                ContractDetailsTabs.payments =>
                  ContractPaymentsTab(details: details),
                ContractDetailsTabs.items => ContractItemsTab(details: details),
                ContractDetailsTabs.info => ContractInfoTab(details: details),
                _ => ContractInstallmentsTab(details: details),
              },
              SliverToBoxAdapter(child: SizedBox(height: 32.h)),
            ],
          ),
        );
      },
    );
  }
}
