// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter، فبنخفيها من هنا.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/client_details_model.dart';
import 'client_statement_card.dart';

/// تبويب "البيانات": كشف الحساب المختصر وكل حقول العميل.
///
/// بيرجع sliver لأنه جزء من `CustomScrollView` الشاشة.
class ClientInfoTab extends StatelessWidget {
  const ClientInfoTab({super.key, required this.client});

  final ClientDetails client;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    final address = client.detailedAddress(
      buildingLabel: 'clients.building'.tr(),
      floorLabel: 'clients.floor'.tr(),
      departmentLabel: 'clients.department'.tr(),
    );

    // أي حقل قيمته null بيتخفي.
    final rows = <AppInfoRowData>[
      if (client.clientCode != null)
        AppInfoRowData(Icons.tag, 'clients.client_code'.tr(), client.clientCode!,
            isLtr: true),
      AppInfoRowData(Icons.phone_outlined, 'clients.phone'.tr(),
          AppFormat.phone(client.phoneNumber),
          isLtr: true),
      if (client.whatsappNumber != null)
        AppInfoRowData(Icons.chat_outlined, 'clients.whatsapp_number'.tr(),
            client.whatsappNumber!,
            isLtr: true),
      if (client.email != null)
        AppInfoRowData(Icons.email_outlined, 'clients.email'.tr(), client.email!,
            isLtr: true),
      if (client.nationalId != null)
        AppInfoRowData(Icons.badge_outlined, 'clients.national_id'.tr(),
            client.nationalId!,
            isLtr: true),
      if (client.occupation != null)
        AppInfoRowData(Icons.work_outline, 'clients.occupation'.tr(),
            client.occupation!),
      if (address.isNotEmpty)
        AppInfoRowData(
            Icons.location_on_outlined, 'clients.address'.tr(), address),
      if (client.createdAt != null)
        AppInfoRowData(Icons.event_outlined, 'clients.created_at'.tr(),
            AppFormat.date(client.createdAt)),
    ];

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 16.h, horizontal, 0),
      sliver: SliverList.list(
        children: [
          ClientStatementCard(clientId: client.id),
          SizedBox(height: 12.h),
          AppInfoCard(rows: rows),
        ],
      ),
    );
  }
}
