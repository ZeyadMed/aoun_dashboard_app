import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import 'contract_statement_pdf.dart';
import 'contract_statement_text.dart';

enum _ShareTarget { pdf, client, whatsapp, copy }

/// مشاركة كشف حساب العقد: ملف PDF، أو نص للعميل على واتساب أو لأي حد،
/// أو نسخ النص.
abstract final class ContractShareSheet {
  const ContractShareSheet._();

  static Future<void> show(
    BuildContext context, {
    required ContractDetails details,
  }) async {
    final hasPhone = details.client.phoneNumber.isNotEmpty;

    final target = await showModalBottomSheet<_ShareTarget>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  'contracts.share_statement'.tr(),
                  style: AppTextTheme.h4,
                ),
              ),
              SizedBox(height: 8.h),
              _Option(
                icon: Icons.picture_as_pdf_outlined,
                color: AppColors.error,
                label: 'contracts.share_pdf'.tr(),
                onTap: () => Navigator.of(sheetContext).pop(_ShareTarget.pdf),
              ),
              if (hasPhone)
                _Option(
                  icon: Icons.chat,
                  color: AppColors.whatsapp,
                  label: 'contracts.share_to_client'.tr(),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_ShareTarget.client),
                ),
              _Option(
                icon: Icons.share_outlined,
                color: AppColors.mainAppColor,
                label: 'contracts.share_whatsapp'.tr(),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_ShareTarget.whatsapp),
              ),
              _Option(
                icon: Icons.copy_outlined,
                color: AppColors.textSecondary,
                label: 'contracts.copy_statement'.tr(),
                onTap: () => Navigator.of(sheetContext).pop(_ShareTarget.copy),
              ),
            ],
          ),
        ),
      ),
    );

    if (target == null || !context.mounted) return;

    String text() => ContractStatementText.build(details);

    switch (target) {
      case _ShareTarget.pdf:
        await _sharePdf(context, details);

      case _ShareTarget.client:
        final ok = await AppLauncher.whatsapp(
          details.client.phoneNumber,
          message: text(),
        );
        if (!ok && context.mounted) {
          AppSnack.error(context, 'common.app_not_installed'.tr());
        }

      case _ShareTarget.whatsapp:
        final ok = await AppLauncher.whatsappShare(text());
        if (!ok && context.mounted) {
          AppSnack.error(context, 'common.app_not_installed'.tr());
        }

      case _ShareTarget.copy:
        await Clipboard.setData(ClipboardData(text: text()));
        if (context.mounted) {
          AppSnack.success(context, 'contracts.copied'.tr());
        }
    }
  }

  /// بيجهّز الملف ورا dialog تحميل، وبعدين بيفتح قايمة المشاركة.
  static Future<void> _sharePdf(
    BuildContext context,
    ContractDetails details,
  ) async {
    final origin = _originOf(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    context.showLoadingDialog(message: 'contracts.pdf_preparing'.tr());

    Uint8List? bytes;
    try {
      bytes = await ContractStatementPdf.build(details);
    } on Object catch (error, stackTrace) {
      loggerError('Contract PDF failed: $error\n$stackTrace');
    } finally {
      navigator.pop();
    }

    final shared = bytes != null &&
        await AppPdf.share(
          bytes,
          fileName: 'contract-${details.id}.pdf',
          origin: origin,
        );
    if (!shared && context.mounted) {
      AppSnack.error(context, 'contracts.pdf_failed'.tr());
    }
  }

  /// مكان زرار المشاركة على الشاشة، عشان قايمة الآيباد تطلع جنبه.
  static Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
      leading: Icon(icon, size: 22.sp, color: color),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body2,
      ),
    );
  }
}
