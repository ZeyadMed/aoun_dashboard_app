import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/common_widget/pdf_share_button.dart';
import '../logic/company_statement_bloc.dart';
import 'company_statement_pdf.dart';

/// مشاركة كشف حساب الشركة PDF بكل صفحاته وبالفلاتر الحالية.
class CompanyStatementShareAction extends StatelessWidget {
  const CompanyStatementShareAction({super.key});

  @override
  Widget build(BuildContext context) {
    final ready = context.select<CompanyStatementBloc, bool>(
      (bloc) => bloc.state.data != null,
    );
    if (!ready) return const SizedBox.shrink();

    return PdfShareButton(
      tooltip: 'shareholders.share_statement'.tr(),
      onBuild: () async {
        final bloc = context.read<CompanyStatementBloc>();
        final filter = bloc.filter;
        final result = await bloc.fetchAll();
        final statement = result.fold((_) => null, (s) => s);
        if (statement == null) return null;
        return (
          bytes: await CompanyStatementPdf.build(statement, filter),
          name: 'company-statement-${AppFormat.apiDate(DateTime.now())}.pdf',
        );
      },
    );
  }
}
