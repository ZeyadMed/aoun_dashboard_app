import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/contract_details_model.dart';
import '../screens/contract_details/presentation/logic/contract_details_bloc.dart';
import '../screens/contract_form/presentation/screen/contract_form_screen.dart';
import '../screens/direct_contract/presentation/screen/direct_contract_screen.dart';

/// تعديل عقد: بيفتح فورم العقد المباشر أو العادي حسب نوع العقد نفسه.
///
/// الطبيعي إن شاشة التفاصيل بتبعت العقد في `extra`. لو اتفتح من لينك
/// مباشر، بيجيب التفاصيل الأول (`GET contracts/{id}/details`).
class ContractEditGate extends StatelessWidget {
  const ContractEditGate({super.key, required this.contractId, this.initial});

  final int contractId;
  final ContractDetails? initial;

  @override
  Widget build(BuildContext context) {
    final details = initial;
    if (details != null) return _screenFor(details);

    return BlocProvider<ContractDetailsBloc>(
      create: (_) =>
          getIt<ContractDetailsBloc>()
            ..add(LoadContractDetailsEvent(contractId)),
      child: BlocConsumer<ContractDetailsBloc, ContractDetailsState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == Status.failure &&
            current.data == null,
        listener: (context, state) =>
            AppSnack.error(context, 'direct_contract.details_failed'.tr()),
        // بعد ما الفورم يتفتح، تحديث التفاصيل ميبنيهوش من جديد.
        buildWhen: (previous, current) => previous.data == null,
        builder: (context, state) {
          final loaded = state.data;
          if (loaded != null) return _screenFor(loaded);

          return Scaffold(
            appBar: const CustomAppBar(title: 'contracts.edit_title'),
            body: Center(
              child: state.status == Status.failure
                  ? AppErrorView(
                      message: 'direct_contract.details_failed'.tr(),
                      onRetry: () => context.read<ContractDetailsBloc>().add(
                        LoadContractDetailsEvent(contractId),
                      ),
                    )
                  : const CircularProgressIndicator.adaptive(),
            ),
          );
        },
      ),
    );
  }

  Widget _screenFor(ContractDetails details) =>
      details.contract.isDirectContract && details.isEditable
      ? DirectContractScreen(initial: details)
      : ContractFormScreen(contractId: contractId, initial: details);
}
