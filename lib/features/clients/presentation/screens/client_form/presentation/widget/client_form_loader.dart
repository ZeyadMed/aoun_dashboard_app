import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../models/client_details_model.dart';
import '../../../client_details/presentation/logic/client_details_bloc.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// بيجيب بيانات العميل الكاملة قبل فتح فورم التعديل.
///
/// الطبيعي إن شاشة التفاصيل بتبعت البيانات في `extra`. الـ loader ده
/// للحالة اللي الشاشة اتفتحت فيها من لينك مباشر من غيرها — ومينفعش
/// نفتح الفورم فاضي، لأن أي حقل اختياري مش متبعت بيتمسح على السيرفر.
class ClientFormLoader extends StatelessWidget {
  const ClientFormLoader({
    super.key,
    required this.clientId,
    required this.builder,
  });

  final int clientId;
  final Widget Function(ClientDetails client) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ClientDetailsBloc>(
      create: (_) =>
          getIt<ClientDetailsBloc>()..add(LoadClientDetailsEvent(clientId)),
      child: BlocBuilder<ClientDetailsBloc, ClientDetailsState>(
        builder: (context, state) {
          final client = state.data?.client;
          if (client != null) return builder(client);

          return Center(
            child: state.status == Status.failure
                ? AppErrorView(
                    message: state.errorMessage ?? 'common.error'.tr(),
                    onRetry: () => context
                        .read<ClientDetailsBloc>()
                        .add(LoadClientDetailsEvent(clientId)),
                  )
                : const CircularProgressIndicator.adaptive(),
          );
        },
      ),
    );
  }
}
