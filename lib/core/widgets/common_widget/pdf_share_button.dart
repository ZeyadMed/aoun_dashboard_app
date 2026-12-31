import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../extensions/extensions.dart';
import '../../helpers/helpers.dart';
import '../widgets.dart';

/// ملف جاهز للمشاركة.
typedef PdfFile = ({Uint8List bytes, String name});

/// زرار مشاركة PDF في الـ AppBar: بيعرض تحميل، ويجهّز الملف بـ [build]، ويفتح
/// قايمة المشاركة.
class PdfShareButton extends StatelessWidget {
  const PdfShareButton({super.key, required this.tooltip, required this.onBuild});

  /// نص مترجم جاهز.
  final String tooltip;

  /// بيجيب البيانات ويعمل الملف. `null` = البيانات مجتش (رسالة خطأ).
  final Future<PdfFile?> Function() onBuild;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: () => _share(context),
      icon: Icon(Icons.ios_share, size: 22.sp),
    );
  }

  Future<void> _share(BuildContext context) async {
    // مكان الزرار: الآيباد بيعرض القايمة جنبه.
    final box = context.findRenderObject();
    final origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final navigator = Navigator.of(context, rootNavigator: true);
    context.showLoadingDialog(message: 'common.pdf_preparing'.tr());

    PdfFile? file;
    try {
      file = await onBuild();
    } on Object catch (error, stackTrace) {
      loggerError('PDF build failed: $error\n$stackTrace');
    } finally {
      navigator.pop();
    }

    final shared =
        file != null &&
        await AppPdf.share(file.bytes, fileName: file.name, origin: origin);
    if (!shared && context.mounted) {
      AppSnack.error(context, 'common.pdf_failed'.tr());
    }
  }
}
