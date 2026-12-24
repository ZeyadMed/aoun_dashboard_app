import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/contract_collect_bloc.dart';

/// رسايل الخطأ من السيرفر ("مبلغ الدفعة يتجاوز الرصيد المتبقي..."،
/// "لا يمكن استخدام خزائن الأرباح..."، 403 للمندوب...) زي ما هي.
///
/// النجاح مش هنا: الشاشة نفسها بتتحوّل لشاشة "تم التحصيل".
class ContractCollectListener extends StatelessWidget {
  const ContractCollectListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContractCollectBloc, ContractCollectState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure,
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
