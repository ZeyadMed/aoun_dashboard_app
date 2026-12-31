import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/common_widget/pdf_share_button.dart';
import '../logic/shareholder_statement_bloc.dart';
import 'shareholder_statement_pdf.dart';

/// مشاركة كشف الحساب PDF — بيتعمل في التطبيق (مفيش endpoint)، بكل
/// الصفحات بالفلاتر الحالية.
class StatementShareAction extends StatelessWidget {
  const StatementShareAction({super.key});

  @override
  Widget build(BuildContext context) {
    final ready = context.select<ShareholderStatementBloc, bool>(
      (bloc) => bloc.state.data != null,
    );
    if (!ready) return const SizedBox.shrink();

    return PdfShareButton(
      tooltip: 'shareholders.share_statement'.tr(),
      onBuild: () async {
        final bloc = context.read<ShareholderStatementBloc>();
        final filter = bloc.filter;
        final result = await bloc.fetchAll();
        final statement = result.fold((_) => null, (s) => s);
        if (statement == null) return null;
        final date = AppFormat.apiDate(DateTime.now());
        return (
          bytes: await ShareholderStatementPdf.build(statement, filter),
          name: 'statement-${statement.shareholder.id}-$date.pdf',
        );
      },
    );
  }
}
