import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../contracts/models/contract_client_ref.dart';
import '../../../../../../contracts/presentation/shared/new_contract_sheet.dart';
import '../logic/client_details_bloc.dart';

/// "عقد جديد" — بيسأل من المخزن ولا مباشر، وبعدها بيفتح الفورم والعميل
/// محدد فيه مسبقاً (بالاسم، من غير ما الفورم يطلبه تاني).
class NewContractFab extends StatelessWidget {
  const NewContractFab({super.key, required this.clientId});

  final int clientId;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'client-new-contract-fab',
      onPressed: () {
        final client = context.read<ClientDetailsBloc>().state.data?.client;
        unawaited(
          NewContractSheet.show(
            context,
            client: ContractClientRef(
              id: clientId,
              name: client?.fullName ?? '',
              phone: client?.phoneNumber,
            ),
          ),
        );
      },
      backgroundColor: AppColors.mainAppColor,
      icon: Icon(Icons.note_add_outlined, size: 20.sp, color: Colors.white),
      label: Text('clients.new_contract'.tr(), style: AppTextTheme.buttonSmall),
    );
  }
}
