import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../models/home_summary_model.dart';
import '../logic/home_blocs.dart';
import 'home_hero_card.dart';
import 'home_kpi_card.dart';
import 'home_section_frame.dart';

/// القسم 1 (Sliver): الكارت الكبير، وGrid الكروت، وشريط التنبيهات.
class HomeKpiSection extends StatelessWidget {
  const HomeKpiSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeSummaryBloc, BaseState<HomeSummary>>(
      builder: (context, state) {
        if (state.failure is ForbiddenFailure) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final summary = state.data;
        if (summary == null) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 20.h),
              child: state.status == Status.failure
                  ? HomeSectionError(
                      message: state.errorMessage,
                      onRetry: () => context
                          .read<HomeSummaryBloc>()
                          .add(const LoadHomeSectionEvent()),
                    )
                  : const _KpiLoading(),
            ),
          );
        }

        final permissions = getIt<PermissionsService>();
        final cardExtent = HomeKpiCard.extent();
        final gridItems = _gridItems(summary, permissions);
        final alertItems = _alertItems(summary);

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(child: HomeHeroCard(summary: summary)),
            SliverToBoxAdapter(child: SizedBox(height: 12.h)),
            SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:
                    context.responsiveValue(smallMobile: 2, mobile: 2, tablet: 3),
                mainAxisExtent: cardExtent,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => HomeKpiCard(item: gridItems[index]),
                childCount: gridItems.length,
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 12.h)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: cardExtent,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: alertItems.length,
                  separatorBuilder: (_, _) => SizedBox(width: 10.w),
                  itemBuilder: (context, index) => HomeKpiCard(
                    item: alertItems[index],
                    width: context.isTablet ? 200.r : 170.w,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 20.h)),
          ],
        );
      },
    );
  }

  /// كروت الـ Grid بالترتيب المطلوب. للمندوب: "الخزنة الرئيسية" بتبقى
  /// "خزنة أرباحي"، و"الأرباح الموزعة" و"ضريبة الربع" بيتخفوا (دايماً 0).
  List<KpiItem> _gridItems(HomeSummary s, PermissionsService permissions) {
    final isRep = permissions.isRepresentative;
    final isLoss = s.totalProfit < 0;

    return [
      KpiItem(
        icon: Icons.people_alt_outlined,
        title: 'home.kpi.installment_clients'.tr(),
        value: s.installmentClientsCount,
        isMoney: false,
        subtitle: 'home.kpi.added_this_month'.tr(
          namedArgs: {
            'count': AppFormat.integer(s.installmentClientsAddedThisMonth),
          },
        ),
      ),
      KpiItem(
        icon: Icons.account_balance_wallet_outlined,
        title: 'home.kpi.total_dues'.tr(),
        value: s.totalDuesAmount,
        subtitle: 'home.kpi.on_clients'.tr(
          namedArgs: {'count': AppFormat.integer(s.totalDuesClientsCount)},
        ),
      ),
      KpiItem(
        icon: Icons.trending_up,
        title: 'home.kpi.monthly_profit'.tr(),
        value: s.monthlyProfit,
        tone: s.monthlyProfit < 0 ? KpiTone.negative : KpiTone.normal,
        subtitle: 'home.kpi.margin'.tr(
          namedArgs: {'percent': AppFormat.percent(s.monthlyProfitMarginPercent)},
        ),
      ),
      KpiItem(
        icon: Icons.savings_outlined,
        title: 'home.kpi.total_profit'.tr(),
        value: s.totalProfit,
        tone: isLoss ? KpiTone.negative : KpiTone.normal,
        subtitle: isLoss ? 'home.kpi.loss'.tr() : null,
      ),
      KpiItem(
        icon: Icons.account_balance_outlined,
        title: isRep
            ? 'home.kpi.my_profit_treasury'.tr()
            : 'home.kpi.main_treasury'.tr(),
        value: s.mainTreasuryBalance,
      ),
      KpiItem(
        icon: Icons.handshake_outlined,
        title: isRep ? 'home.kpi.my_commission'.tr() : 'home.kpi.commission'.tr(),
        value: s.representativeCommission,
      ),
      KpiItem(
        icon: Icons.money_off_outlined,
        title: 'home.kpi.expenses'.tr(),
        value: s.totalExpenses,
        tone: KpiTone.negativeSoft,
      ),
      KpiItem(
        icon: Icons.attach_money,
        title: 'home.kpi.revenues'.tr(),
        value: s.totalRevenues,
        tone: KpiTone.positiveSoft,
      ),
      if (permissions.canViewCompanyFinancials) ...[
        KpiItem(
          icon: Icons.pie_chart_outline,
          title: 'home.kpi.distributed_profit'.tr(),
          value: s.distributedProfit,
        ),
        KpiItem(
          icon: Icons.receipt_long_outlined,
          title: 'home.kpi.quarter_tax'.tr(),
          value: s.quarterTax,
        ),
      ],
    ];
  }

  /// شريط التنبيهات الأفقي: المتعثرين، المنتظمين، نواقص المخزون.
  List<KpiItem> _alertItems(HomeSummary s) => [
        KpiItem(
          icon: Icons.warning_amber_rounded,
          title: 'home.kpi.delinquent'.tr(),
          value: s.delinquentAmount,
          tone: KpiTone.warning,
          subtitle: 'home.kpi.delinquent_sub'.tr(
            namedArgs: {'count': AppFormat.integer(s.delinquentClientsCount)},
          ),
        ),
        KpiItem(
          icon: Icons.verified_outlined,
          title: 'home.kpi.excellent'.tr(),
          value: s.excellentClientsCount,
          isMoney: false,
          tone: KpiTone.success,
          subtitle: 'home.kpi.excellent_sub'.tr(
            namedArgs: {'percent': AppFormat.percent(s.excellentPercent)},
          ),
        ),
        KpiItem(
          icon: Icons.inventory_2_outlined,
          title: 'home.kpi.low_stock'.tr(),
          value: s.lowStockProductsCount,
          isMoney: false,
          tone: s.lowStockProductsCount > 0 ? KpiTone.warning : KpiTone.normal,
          subtitle: 'home.kpi.low_stock_sub'.tr(),
        ),
      ];
}

/// Shimmer بنفس شكل القسم: كارت كبير وتحته 3 صفوف كروت.
class _KpiLoading extends StatelessWidget {
  const _KpiLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const HomeShimmerBox(height: 140),
        for (var i = 0; i < 3; i++) ...[
          SizedBox(height: 10.h),
          Row(
            children: [
              const Expanded(child: HomeShimmerBox(height: 110)),
              SizedBox(width: 10.w),
              const Expanded(child: HomeShimmerBox(height: 110)),
            ],
          ),
        ],
      ],
    );
  }
}
