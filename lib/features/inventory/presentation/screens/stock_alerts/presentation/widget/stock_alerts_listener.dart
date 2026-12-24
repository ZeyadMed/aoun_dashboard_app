import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/stock_alerts_bloc.dart';

/// رسالة لو التحديث فشل والتنبيهات القديمة لسه ظاهرة.
class StockAlertsListener extends StatelessWidget {
  const StockAlertsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<StockAlertsBloc, StockAlertsState>(
      listenWhen: (p, c) =>
          p.status != c.status && c.status == Status.failure && c.data != null,
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
