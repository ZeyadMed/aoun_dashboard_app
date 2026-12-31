import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/reminder/client_reminder_sheet.dart';
import '../logic/client_contracts_bloc.dart';

/// "تذكير بإجمالي المتأخرات" فوق العقود — بيظهر لو فيه عقد عليه باقي.
class ClientRemindAllButton extends StatelessWidget {
  const ClientRemindAllButton({super.key, required this.clientId});

  final int clientId;

  @override
  Widget build(BuildContext context) {
    final hasDue = context.select<ClientContractsBloc, bool>(
      (bloc) => bloc.state.data?.items.data.any((c) => c.isDue) ?? false,
    );
    if (!hasDue) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: OutlinedButton.icon(
        onPressed: () => ClientReminderSheet.show(context, clientId: clientId),
        style: OutlinedButton.styleFrom(
          minimumSize: Size(double.infinity, 44.h),
          side: const BorderSide(color: AppColors.whatsapp),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
        icon: Icon(Icons.chat_outlined, size: 18.sp, color: AppColors.whatsapp),
        label: Text(
          'client_reminder.open_total'.tr(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
