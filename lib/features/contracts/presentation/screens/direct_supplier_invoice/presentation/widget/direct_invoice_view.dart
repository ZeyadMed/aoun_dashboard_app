import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/constant/app_breakpoints.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../direct_contract/presentation/logic/direct_contract_lookups_bloc.dart';
import '../../../direct_contract/presentation/widget/direct_contract_loader.dart';
import '../../data/direct_invoice_args.dart';
import 'direct_invoice_bottom_bar.dart';
import 'direct_invoice_controller.dart';
import 'direct_invoice_form.dart';

/// بيملك الـ controller، وبيرجّع الـ draft بـ `pop` (مفيش أي حفظ هنا).
class DirectInvoiceView extends StatefulWidget {
  const DirectInvoiceView({super.key, required this.args});

  final DirectInvoiceArgs args;

  @override
  State<DirectInvoiceView> createState() => _DirectInvoiceViewState();
}

class _DirectInvoiceViewState extends State<DirectInvoiceView> {
  late final DirectInvoiceController _controller = DirectInvoiceController(
    widget.args,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    FocusScope.of(context).unfocus();
    final problem = _controller.confirmProblem();
    if (problem != null) {
      (problem.warning ? AppSnack.warning : AppSnack.error)(
        context,
        problem.message,
      );
      return;
    }
    context.pop(_controller.toDraft());
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select<DirectContractLookupsBloc, bool>(
      (bloc) =>
          bloc.state.status == Status.loading ||
          bloc.state.status == Status.initial,
    );

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.isTablet
                        ? AppBreakpoints.maxContentWidth
                        : double.infinity,
                  ),
                  child: loading
                      ? const DirectContractLoader(
                          message: 'direct_invoice.loading',
                        )
                      : DirectInvoiceForm(controller: _controller),
                ),
              ),
            ),
          ),
          DirectInvoiceBottomBar(
            isEditDraft: widget.args.isEditDraft,
            onCancel: () => context.pop(),
            onConfirm: !loading && _controller.canConfirm ? _confirm : null,
          ),
        ],
      ),
    );
  }
}
