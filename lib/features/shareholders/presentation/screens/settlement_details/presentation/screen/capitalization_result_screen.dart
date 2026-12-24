import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../widget/settlement_view.dart';

/// نتيجة "إضافة الكل لرأس المال" — ملهاش endpoint تفاصيل، فبتتعرض من رد
/// التنفيذ بس.
class CapitalizationResultScreen extends StatelessWidget {
  const CapitalizationResultScreen({super.key, this.result});

  final ProfitSettlement? result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    return Scaffold(
      appBar: const CustomAppBar(title: 'shareholders.capitalize_all_title'),
      body: r == null
          ? AppEmptyView(
              title: 'shareholders.result_unavailable'.tr(),
              subtitle: '',
            )
          : SettlementView(settlement: r, justRan: true),
    );
  }
}
