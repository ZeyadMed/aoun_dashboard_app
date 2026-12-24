import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/monthly_profits_bloc.dart';

/// رسالة لو التحديث فشل والبيانات القديمة لسه ظاهرة.
class MonthlyProfitsListener extends StatelessWidget {
  const MonthlyProfitsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<MonthlyProfitsBloc, MonthlyProfitsState>(
      listenWhen: (p, c) =>
          p.status != c.status && c.status == Status.failure && c.data != null,
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
