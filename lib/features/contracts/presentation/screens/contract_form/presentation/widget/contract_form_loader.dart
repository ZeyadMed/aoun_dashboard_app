import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../contract_details/presentation/logic/contract_details_bloc.dart';

/// بيجيب تفاصيل العقد قبل فتح فورم التعديل.
///
/// الطبيعي إن شاشة التفاصيل بتبعتها في `extra`. ده للحالة اللي الفورم
/// اتفتح فيها من لينك مباشر — ومينفعش يتفتح فاضي، لأن التعديل بيبعت
/// العقد كله.
class ContractFormLoader extends StatelessWidget {
  const ContractFormLoader({
    super.key,
    required this.contractId,
    required this.builder,
  });

  final int contractId;
  final Widget Function(ContractDetails details) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContractDetailsBloc>(
      create: (_) => getIt<ContractDetailsBloc>()
        ..add(LoadContractDetailsEvent(contractId)),
      child: BlocBuilder<ContractDetailsBloc, ContractDetailsState>(
        // بعد ما الفورم يتفتح، تحديث التفاصيل (بعد الحفظ مثلاً) ميبنيهوش
        // من جديد.
        buildWhen: (previous, current) => previous.data == null,
        builder: (context, state) {
          final details = state.data;
          if (details != null) return builder(details);

          return Center(
            child: state.status == Status.failure
                ? AppErrorView(
                    message: state.errorMessage ?? 'common.error'.tr(),
                    onRetry: () => context
                        .read<ContractDetailsBloc>()
                        .add(LoadContractDetailsEvent(contractId)),
                  )
                : const CircularProgressIndicator.adaptive(),
          );
        },
      ),
    );
  }
}
