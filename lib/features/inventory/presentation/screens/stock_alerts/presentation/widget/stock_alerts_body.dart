import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/stock_alert_model.dart';
import '../../../../shared/logic/stock_alerts_bloc.dart';
import 'stock_alert_card.dart';
import 'stock_alerts_filter_chips.dart';

/// الـ Chips فوق وليستة التنبيهات تحت. الفلترة بالمستوى محلية (الرد فيه
/// كل المنتجات)، وفي "الكل" المنتجات الكافية بتتخفي.
class StockAlertsBody extends StatefulWidget {
  const StockAlertsBody({super.key});

  @override
  State<StockAlertsBody> createState() => _StockAlertsBodyState();
}

class _StockAlertsBodyState extends State<StockAlertsBody> {
  StockLevel? _level;

  Future<void> _refresh(StockAlertsBloc bloc) async {
    bloc.add(const LoadStockAlertsEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StockAlertsBloc, StockAlertsState>(
      builder: (context, state) {
        final bloc = context.read<StockAlertsBloc>();
        final data = state.data;

        if (data == null) {
          return state.status == Status.failure
              ? AppErrorView(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => bloc.add(const LoadStockAlertsEvent()),
                )
              : const AppLoadingListView(height: 140);
        }

        final alerts = data.filtered(_level);
        return Column(
          children: [
            SizedBox(height: 4.h),
            StockAlertsFilterChips(
              summary: data.summary,
              selected: _level,
              onSelected: (level) => setState(() => _level = level),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(bloc),
                child: alerts.isEmpty
                    ? const _ScrollableEmpty()
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsetsDirectional.only(
                          start: context.contentHorizontalPadding(16.w),
                          end: context.contentHorizontalPadding(16.w),
                          top: 4.h,
                          bottom: 24.h,
                        ),
                        itemCount: alerts.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (context, i) =>
                            StockAlertCard(alert: alerts[i]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyView(
            title: 'stock_alerts.empty_title'.tr(),
            subtitle: 'stock_alerts.empty_sub'.tr(),
            icon: Icons.verified_outlined,
          ),
        ),
      ),
    );
  }
}
