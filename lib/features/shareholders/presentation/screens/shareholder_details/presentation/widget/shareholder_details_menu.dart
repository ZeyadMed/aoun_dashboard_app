import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';
import '../logic/shareholder_details_bloc.dart';

enum _MenuAction { edit, delete }

/// تعديل وحذف المساهم — `Shareholders.FullAccess`.
class ShareholderDetailsMenu extends StatelessWidget {
  const ShareholderDetailsMenu({super.key});

  Future<void> _delete(BuildContext context, Shareholder s) async {
    final bloc = context.read<ShareholderActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'shareholders.delete_title'.tr(),
      message: 'shareholders.delete_body'.tr(namedArgs: {'name': s.name}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteShareholderEvent(s.id));
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canEditShareholders) {
      return const SizedBox.shrink();
    }
    final shareholder = context.select<ShareholderDetailsBloc, Shareholder?>(
      (bloc) => bloc.state.data,
    );
    if (shareholder == null) return const SizedBox.shrink();

    return PopupMenuButton<_MenuAction>(
      icon: Icon(Icons.more_vert, size: 22.sp),
      onSelected: (action) => switch (action) {
        _MenuAction.edit => context.push(
          AppRouter.shareholderEditPath(shareholder.id),
          extra: shareholder,
        ),
        _MenuAction.delete => _delete(context, shareholder),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _MenuAction.edit,
          child: Text('common.edit'.tr(), style: AppTextTheme.body2),
        ),
        PopupMenuItem(
          value: _MenuAction.delete,
          child: Text(
            'common.delete'.tr(),
            style: AppTextTheme.body2.copyWith(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
