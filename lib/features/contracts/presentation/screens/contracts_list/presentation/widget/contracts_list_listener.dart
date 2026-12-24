import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/contracts_list_bloc.dart';

/// بيعرض رسالة لو التحديث فشل والليستة القديمة لسه ظاهرة.
///
/// لو الليستة فاضية الخطأ بيتعرض مكانها، ولو فشل تحميل صفحة إضافية
/// بيظهر زرار إعادة المحاولة في آخرها — فمفيش داعي لـ SnackBar فيهم.
class ContractsListListener extends StatelessWidget {
  const ContractsListListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContractsListBloc, ContractsListState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure &&
          (current.data?.data.isNotEmpty ?? false),
      listener: (context, state) => AppSnack.error(
        context,
        state.errorMessage ?? 'common.error'.tr(),
      ),
      child: child,
    );
  }
}
