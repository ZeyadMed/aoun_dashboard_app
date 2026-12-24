import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/vouchers/logic/voucher_details_bloc.dart';
import 'voucher_receipt_pdf.dart';

/// زرار مشاركة الإيصال كـ PDF في الـ AppBar — بيظهر لما السند يوصل.
class VoucherShareAction extends StatelessWidget {
  const VoucherShareAction({super.key});

  @override
  Widget build(BuildContext context) {
    final voucher = context.select<VoucherDetailsBloc, Voucher?>(
      (bloc) => bloc.state.data,
    );
    if (voucher == null) return const SizedBox.shrink();

    return Builder(
      builder: (buttonContext) => IconButton(
        tooltip: 'vouchers.share_receipt'.tr(),
        onPressed: () => _share(buttonContext, voucher),
        icon: Icon(Icons.ios_share, size: 22.sp),
      ),
    );
  }

  /// بيجهّز الملف ورا dialog تحميل، وبعدين بيفتح قايمة المشاركة.
  static Future<void> _share(BuildContext context, Voucher voucher) async {
    final origin = _originOf(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    context.showLoadingDialog(message: 'vouchers.pdf_preparing'.tr());

    Uint8List? bytes;
    try {
      bytes = await VoucherReceiptPdf.build(voucher);
    } on Object catch (error, stackTrace) {
      loggerError('Voucher PDF failed: $error\n$stackTrace');
    } finally {
      navigator.pop();
    }

    final shared =
        bytes != null &&
        await AppPdf.share(
          bytes,
          fileName:
              'voucher-${voucher.voucherNumber.isEmpty ? voucher.id : voucher.voucherNumber}.pdf',
          origin: origin,
        );
    if (!shared && context.mounted) {
      AppSnack.error(context, 'vouchers.pdf_failed'.tr());
    }
  }

  static Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
