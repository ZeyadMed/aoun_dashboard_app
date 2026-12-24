import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/due_installment_model.dart';
import '../logic/due_installments_bloc.dart';

/// بيعرض رسالة لو التحديث فشل والليستة القديمة لسه ظاهرة.
///
/// لو الليستة فاضية الخطأ بيتعرض مكانها، ولو فشل تحميل صفحة إضافية بيظهر
/// زرار إعادة المحاولة في آخرها.
class DueInstallmentsListener extends StatelessWidget {
  const DueInstallmentsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<DueInstallmentsBloc,
        BaseState<PaginatedResponse<DueInstallment>>>(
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
