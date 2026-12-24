import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/widgets/widgets.dart';
import '../logic/representative_statement_bloc.dart';

/// بحث باسم العميل — الـ debounce في الـ bloc. بيأثر على العقود والـ
/// totals بس، مش الملخص.
class StatementSearchField extends StatefulWidget {
  const StatementSearchField({super.key});

  @override
  State<StatementSearchField> createState() => _StatementSearchFieldState();
}

class _StatementSearchFieldState extends State<StatementSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: context.read<RepresentativeStatementBloc>().search,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RepresentativeStatementBloc>();
    return AppSearchBar(
      controller: _controller,
      hintText: 'representatives.statement_search_hint'.tr(),
      onChanged: (value) => bloc.add(SearchStatementEvent(value)),
      onClear: () {
        _controller.clear();
        bloc.add(const SearchStatementEvent(''));
      },
    );
  }
}
