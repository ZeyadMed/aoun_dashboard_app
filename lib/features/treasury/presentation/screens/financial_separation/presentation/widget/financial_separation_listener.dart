import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/financial_separation_bloc.dart';

/// رسالة لو التحديث فشل والأرقام القديمة لسه ظاهرة.
class FinancialSeparationListener extends StatelessWidget {
  const FinancialSeparationListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FinancialSeparationBloc, FinancialSeparationState>(
      listenWhen: (p, c) =>
          p.status != c.status && c.status == Status.failure && c.data != null,
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
