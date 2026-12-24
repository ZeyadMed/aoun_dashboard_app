import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/contract_collect_model_request.dart';
import 'payment_receipt_pdf.dart';
import 'payment_receipt_text.dart';

/// "إرسال إيصال واتساب" و"طباعة / مشاركة PDF".
class CollectReceiptActions extends StatelessWidget {
  const CollectReceiptActions({super.key, required this.receipt});

  final PaymentReceipt receipt;

  /// على رقم العميل لو موجود، وإلا المستخدم بيختار جهة الاتصال.
  Future<void> _sendWhatsapp(BuildContext context) async {
    final message = PaymentReceiptText.build(receipt);
    final phone = receipt.draft.client.phoneNumber;
    final ok = phone.isNotEmpty
        ? await AppLauncher.whatsapp(phone, message: message)
        : await AppLauncher.whatsappShare(message);
    if (!ok && context.mounted) {
      AppSnack.error(context, 'common.app_not_installed'.tr());
    }
  }

  /// بيجهّز الملف ورا dialog تحميل، وبعدين بيفتح قايمة المشاركة/الطباعة.
  Future<void> _sharePdf(BuildContext context) async {
    final origin = _originOf(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    context.showLoadingDialog(message: 'contracts.pdf_preparing'.tr());

    Uint8List? bytes;
    try {
      bytes = await PaymentReceiptPdf.build(receipt);
    } on Object catch (error, stackTrace) {
      loggerError('Receipt PDF failed: $error\n$stackTrace');
    } finally {
      navigator.pop();
    }

    final shared = bytes != null &&
        await AppPdf.share(
          bytes,
          fileName: 'receipt-${receipt.contractId}-${receipt.result.voucherId}.pdf',
          origin: origin,
        );
    if (!shared && context.mounted) {
      AppSnack.error(context, 'contracts.pdf_failed'.tr());
    }
  }

  /// مكان الزرار على الشاشة، عشان قايمة الآيباد تطلع جنبه.
  static Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14.r),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10.h,
      children: [
        ElevatedButton.icon(
          onPressed: () => _sendWhatsapp(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.whatsapp,
            foregroundColor: Colors.white,
            minimumSize: Size(double.infinity, 50.h),
            shape: shape,
          ),
          icon: Icon(Icons.chat, size: 20.sp),
          label: Text(
            'installments.send_whatsapp'.tr(),
            style: AppTextTheme.button,
          ),
        ),
        Builder(
          // `Builder` عشان `_originOf` ياخد مكان الزرار نفسه.
          builder: (buttonContext) => OutlinedButton.icon(
            onPressed: () => _sharePdf(buttonContext),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.mainAppColor,
              minimumSize: Size(double.infinity, 50.h),
              side: const BorderSide(color: AppColors.mainAppColor),
              shape: shape,
            ),
            icon: Icon(Icons.picture_as_pdf_outlined, size: 20.sp),
            label: Text(
              'installments.share_pdf'.tr(),
              style: AppTextTheme.button.copyWith(
                color: AppColors.mainAppColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
