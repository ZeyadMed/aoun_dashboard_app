import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';

import '../../../../shared/treasury_actions_listener.dart';
import '../logic/finance_list_bloc.dart';

/// رسالة نتيجة الحذف بالسحب. الإضافة والتعديل في الشيت ليهم listener
/// خاص بيعرض الخطأ جوه الفورم.
class FinanceListener extends StatelessWidget {
  const FinanceListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TreasuryActionsListener(onlyDeletes: true, child: child);
  }
}

/// رسالة لو التحديث فشل والليستة القديمة لسه ظاهرة.
class FinanceListListener extends StatelessWidget {
  const FinanceListListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FinanceListBloc, FinanceListState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure &&
          (current.data?.items.data.isNotEmpty ?? false),
      listener: (context, state) =>
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
      child: child,
    );
  }
}
