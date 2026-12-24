import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/widgets.dart';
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

    return Builder(
      builder: (buttonContext) => IconButton(
        tooltip: 'shareholders.share_statement'.tr(),
        onPressed: () => _share(buttonContext),
        icon: Icon(Icons.ios_share, size: 22.sp),
      ),
    );
  }

  static Future<void> _share(BuildContext context) async {
    final bloc = context.read<ShareholderStatementBloc>();
    final origin = _originOf(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    context.showLoadingDialog(message: 'shareholders.pdf_preparing'.tr());

    Uint8List? bytes;
    String fileName = 'statement.pdf';
    try {
      final result = await bloc.fetchAll();
      final statement = result.fold((_) => null, (s) => s);
      if (statement != null) {
        bytes = await ShareholderStatementPdf.build(statement, bloc.filter);
        fileName =
            'statement-${statement.shareholder.id}-${AppFormat.apiDate(DateTime.now())}.pdf';
      }
    } on Object catch (error, stackTrace) {
      loggerError('Shareholder statement PDF failed: $error\n$stackTrace');
    } finally {
      navigator.pop();
    }

    final shared =
        bytes != null &&
        await AppPdf.share(bytes, fileName: fileName, origin: origin);
    if (!shared && context.mounted) {
      AppSnack.error(context, 'shareholders.pdf_failed'.tr());
    }
  }

  static Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
