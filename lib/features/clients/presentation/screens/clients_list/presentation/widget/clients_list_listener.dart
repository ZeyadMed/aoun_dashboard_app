import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../data/clients_list_model_request.dart';
import '../logic/clients_list_bloc.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// بيعرض رسالة لو التحديث فشل والليستة القديمة لسه ظاهرة.
///
/// لو الليستة فاضية، الخطأ بيتعرض مكانها في [ClientsListBody]، ولو فشل
/// تحميل صفحة إضافية بيتعرض زرار إعادة المحاولة في آخر الليستة — فمفيش
/// داعي لـ SnackBar في الحالتين دول.
class ClientsListListener extends StatelessWidget {
  const ClientsListListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientsListBloc, BaseState<ClientsListResponse>>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == Status.failure &&
          (current.data?.clients.data.isNotEmpty ?? false),
      listener: (context, state) => AppSnack.error(
        context,
        state.errorMessage ?? 'common.error'.tr(),
      ),
      child: child,
    );
  }
}
