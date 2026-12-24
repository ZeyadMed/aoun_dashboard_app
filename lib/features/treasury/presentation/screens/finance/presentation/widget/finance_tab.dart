import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../models/finance_entry_model.dart';
import '../logic/finance_list_bloc.dart';
import 'finance_listener.dart';
import 'finance_tab_body.dart';

/// تبويب واحد (مصروفات أو إيرادات) بـ bloc خاص بيه، وبيفضل عايش لما
/// المستخدم يروح للتبويب التاني (الفلاتر والـ scroll مش بيضيعوا).
class FinanceTab extends StatefulWidget {
  const FinanceTab({super.key, required this.kind});

  final FinanceKind kind;

  @override
  State<FinanceTab> createState() => _FinanceTabState();
}

class _FinanceTabState extends State<FinanceTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider<FinanceListBloc>(
      create: (_) =>
          getIt<FinanceListBloc>()..add(InitFinanceListEvent(widget.kind)),
      child: FinanceListListener(child: FinanceTabBody(kind: widget.kind)),
    );
  }
}
