import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/common_widget/pdf_share_button.dart';
import '../../../../shared/sub_accounts_pdf.dart';
import '../logic/sub_accounts_list_bloc.dart';

/// مشاركة كل الحسابات الفرعية (بالبحث والفلتر الحاليين) في ملف PDF واحد،
/// كل حساب في صفحاته.
class SubAccountsShareAction extends StatelessWidget {
  const SubAccountsShareAction({super.key});

  @override
  Widget build(BuildContext context) {
    final hasAccounts = context.select<SubAccountsListBloc, bool>(
      (bloc) => !(bloc.state.data?.isEmpty ?? true),
    );
    if (!hasAccounts) return const SizedBox.shrink();

    return PdfShareButton(
      tooltip: 'sub_accounts.share_all'.tr(),
      onBuild: () async {
        final result = await context
            .read<SubAccountsListBloc>()
            .fetchStatements();
        final statements = result.fold((_) => null, (list) => list);
        if (statements == null) return null;
        return (
          bytes: await SubAccountsPdf.build(statements),
          name: 'sub-accounts-${AppFormat.apiDate(DateTime.now())}.pdf',
        );
      },
    );
  }
}
