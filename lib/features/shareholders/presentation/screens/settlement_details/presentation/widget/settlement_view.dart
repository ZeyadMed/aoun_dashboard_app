import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../shared/notice_banner.dart';
import '../../../../shared/profit_line_card.dart';
import '../../../../shared/profit_totals_grid.dart';

/// تفاصيل تسوية أو نتيجة "رسملة الكل": بانر النجاح (لو لسه متنفذة)،
/// والبيانات، والإجماليات (محسوبة من السطور لو مش راجعة)، والسطور.
class SettlementView extends StatelessWidget {
  const SettlementView({
    super.key,
    required this.settlement,
    this.justRan = false,
  });

  final ProfitSettlement settlement;
  final bool justRan;

  String _bannerText() {
    if (settlement.isCapitalization) {
      return 'shareholders.capitalize_all_done'.tr();
    }
    final voucher = settlement.companyVoucherNumber;
    return voucher == null || voucher.isEmpty
        ? 'shareholders.settlement_done'.tr()
        : 'shareholders.settlement_done_voucher'.tr(
            namedArgs: {'number': voucher},
          );
  }

  @override
  Widget build(BuildContext context) {
    final s = settlement;
    final pad = context.contentHorizontalPadding(16.w);
    final notes = s.notes;
    final balanceAfter = s.companyProfitsTreasuryBalanceAfter;
    final voucher = s.companyVoucherNumber;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 8.h, pad, 24.h),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12.h,
                    children: [
                      if (justRan) NoticeBanner.success(text: _bannerText()),
                      AppInfoCard(
                        rows: [
                          AppInfoRowData(
                            Icons.event_outlined,
                            'shareholders.date'.tr(),
                            AppFormat.date(s.date),
                          ),
                          if (s.profitsTreasuryName.isNotEmpty)
                            AppInfoRowData(
                              Icons.account_balance_outlined,
                              'shareholders.profits_treasury_label'.tr(),
                              s.profitsTreasuryName,
                            ),
                          if (voucher != null && voucher.isNotEmpty)
                            AppInfoRowData(
                              Icons.receipt_long_outlined,
                              'shareholders.company_voucher'.tr(),
                              '#$voucher',
                            ),
                          if (balanceAfter != null)
                            AppInfoRowData(
                              Icons.account_balance_wallet_outlined,
                              'shareholders.profits_balance_after'.tr(),
                              AppFormat.money(balanceAfter),
                            ),
                          if (notes != null)
                            AppInfoRowData(
                              Icons.notes_outlined,
                              'shareholders.notes'.tr(),
                              notes,
                            ),
                        ],
                      ),
                      ProfitTotalsGrid(
                        totalAmount: s.totalAmount,
                        shareholdersShare: s.shareholdersShare,
                        companyShare: s.companyShare,
                        companyOwnProfit: s.companyOwnProfit,
                        shareholdersLabel: s.isCapitalization
                            ? 'shareholders.total_capitalized'
                            : 'shareholders.total_shareholders_share',
                      ),
                      Text(
                        'shareholders.lines_title'.tr(
                          namedArgs: {'count': '${s.lines.length}'},
                        ),
                        style: AppTextTheme.body1.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (s.lines.isEmpty)
                SliverToBoxAdapter(
                  child: AppEmptyView(
                    title: 'shareholders.no_lines'.tr(),
                    subtitle: '',
                    icon: Icons.groups_outlined,
                  ),
                )
              else
                SliverList.separated(
                  itemCount: s.lines.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, i) => ProfitLineCard(
                    line: s.lines[i],
                    shareLabel: s.isCapitalization
                        ? 'shareholders.added_to_capital'
                        : 'shareholders.shareholder_share',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
