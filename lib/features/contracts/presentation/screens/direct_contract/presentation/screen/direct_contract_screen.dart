import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../logic/direct_contract_bloc.dart';
import '../logic/direct_contract_lookups_bloc.dart';
import '../logic/representative_rate_bloc.dart';
import '../widget/direct_contract_view.dart';

/// "عقد بيع مباشر": إنشاء ([initial] = `null`) أو تعديل.
///
/// صفحة full-screen بـ AppBar وشريط أزرار ثابت تحت (الداشبورد بيعرضها
/// Modal). العقد + فاتورة المورد بيتبعتوا في **request واحد**.
class DirectContractScreen extends StatelessWidget {
  const DirectContractScreen({super.key, this.initial, this.clientId});

  /// العقد في التعديل (من `ContractEditGate`).
  final ContractDetails? initial;

  /// العميل المحدد مسبقاً (من شاشة العميل).
  final int? clientId;

  @override
  Widget build(BuildContext context) {
    final title = initial == null
        ? 'direct_contract.title_create'
        : 'direct_contract.title_edit';

    if (!getIt<PermissionsService>().canManageContracts) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<DirectContractBloc>(
          create: (_) => getIt<DirectContractBloc>(),
        ),
        BlocProvider<DirectContractLookupsBloc>(
          create: (_) => getIt<DirectContractLookupsBloc>(),
        ),
        BlocProvider<RepresentativeRateBloc>(
          create: (_) => getIt<RepresentativeRateBloc>(),
        ),
      ],
      child: Scaffold(
        appBar: CustomAppBar(title: title),
        body: DirectContractView(initial: initial, clientId: clientId),
      ),
    );
  }
}
