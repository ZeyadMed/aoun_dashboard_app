import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/balance_check_model_request.dart';
import '../logic/balance_check_bloc.dart';

/// بيعرض SnackBar لو التحديث بالسحب فشل والبيانات القديمة لسه ظاهرة.
class BalanceCheckListener extends StatelessWidget {
  const BalanceCheckListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<BalanceCheckBloc, BaseState<BalanceCheck>>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure &&
          current.data != null,
      listener: (context, state) => AppSnack.error(
        context,
        state.errorMessage ?? 'common.error'.tr(),
      ),
      child: child,
    );
  }
}
