import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../direct_contract/presentation/logic/direct_contract_lookups_bloc.dart';
import '../../data/direct_invoice_args.dart';
import '../widget/direct_invoice_view.dart';

/// فاتورة المورد بتاعة العقد المباشر — بتتفتح فوق الـ wizard.
///
/// ⛔ **مبتحفظش أي حاجة**: بترجع `SupplierInvoiceDraft` بـ `pop`، والـ
/// wizard بيبعتها جوه body العقد في نفس الطلب.
class DirectSupplierInvoiceScreen extends StatelessWidget {
  const DirectSupplierInvoiceScreen({super.key, required this.args});

  final DirectInvoiceArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DirectContractLookupsBloc>(
      // الموردين والخزن بس، بالتوازي (من الكاش لو الـ wizard حمّلهم).
      create: (_) => getIt<DirectContractLookupsBloc>()
        ..add(
          const LoadDirectContractLookupsEvent(
            clients: false,
            representatives: false,
          ),
        ),
      child: Scaffold(
        appBar: CustomAppBar(
          title: args.isEditDraft
              ? 'direct_invoice.title_edit'
              : 'direct_invoice.title',
        ),
        body: DirectInvoiceView(args: args),
      ),
    );
  }
}
