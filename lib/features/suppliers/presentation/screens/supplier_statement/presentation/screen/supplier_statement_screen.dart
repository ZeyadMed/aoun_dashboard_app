import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../shared/logic/supplier_actions_bloc.dart';
import '../logic/supplier_statement_bloc.dart';
import '../widget/supplier_statement_body.dart';
import '../widget/supplier_statement_listener.dart';

/// كشف حساب مورد — محتاج `Suppliers.View`. المندوب بيشوف حسابه هو بس
/// مع المورد، والأدمن بيختار الحساب (الكل / الإدارة / مندوب).
class SupplierStatementScreen extends StatelessWidget {
  const SupplierStatementScreen({super.key, required this.supplierId});

  final int supplierId;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewSuppliers) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'suppliers.statement_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<SupplierStatementBloc>(
          create: (_) =>
              getIt<SupplierStatementBloc>(param1: supplierId)
                ..add(const LoadSupplierStatementEvent()),
        ),
        BlocProvider<SupplierActionsBloc>(
          create: (_) => getIt<SupplierActionsBloc>(),
        ),
        // مناديب فلتر "الحساب" للأدمن بس.
        BlocProvider<ContractLookupsBloc>(
          create: (_) {
            final bloc = getIt<ContractLookupsBloc>();
            if (permissions.canAssignPurchaseRepresentative) {
              bloc.add(
                const LoadContractLookupsEvent({LookupType.representatives}),
              );
            }
            return bloc;
          },
        ),
      ],
      child: const _SupplierStatementView(),
    );
  }
}

class _SupplierStatementView extends StatefulWidget {
  const _SupplierStatementView();

  @override
  State<_SupplierStatementView> createState() => _SupplierStatementViewState();
}

class _SupplierStatementViewState extends State<_SupplierStatementView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return SupplierStatementListener(
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          body: SupplierStatementBody(
            tab: _tab,
            onTabChanged: (index) => setState(() => _tab = index),
          ),
        ),
      ),
    );
  }
}
