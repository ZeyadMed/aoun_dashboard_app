import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/contract_form_validators.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../../../../shared/picker_fields.dart';
import '../../../contract_form/data/contract_calculator.dart';
import '../../data/client_orders_model_request.dart';
import '../logic/client_order_actions_bloc.dart';

/// تحويل طلب العميل لعقود (عقد لكل صنف).
///
/// بترجع أرقام العقود بعد النجاح، و`null` لو المستخدم قفلها. الخطأ من
/// السيرفر (زي "لا توجد كمية كافية...") بيظهر جوه الـ sheet نفسها.
abstract final class ConvertOrderSheet {
  const ConvertOrderSheet._();

  static Future<List<int>?> show(
    BuildContext context, {
    required ClientOrder order,
  }) {
    final lookups = context.read<ContractLookupsBloc>();
    final actions = context.read<ClientOrderActionsBloc>();
    final canAssign = getIt<PermissionsService>().canAssignRepresentative;

    lookups.add(
      LoadContractLookupsEvent({
        LookupType.warehouses,
        LookupType.treasuries,
        if (canAssign) LookupType.representatives,
      }),
    );

    return showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: lookups),
          BlocProvider.value(value: actions),
        ],
        child: _ConvertView(order: order, canAssign: canAssign),
      ),
    );
  }
}

class _ConvertView extends StatefulWidget {
  const _ConvertView({required this.order, required this.canAssign});

  final ClientOrder order;

  /// المندوب والعمولة للأدمن بس.
  final bool canAssign;

  @override
  State<_ConvertView> createState() => _ConvertViewState();
}

class _ConvertViewState extends State<_ConvertView> {
  final _formKey = GlobalKey<FormState>();
  final _commissionController = TextEditingController();
  final _notesController = TextEditingController();

  int? _warehouseId;
  int? _treasuryId;

  /// `0` = الإدارة.
  late int? _representativeId = widget.canAssign ? 0 : null;
  DateTime _saleDate = DateUtils.dateOnly(DateTime.now());
  late DateTime? _firstInstallmentDate = widget.order.hasInstallmentItems
      ? ContractCalculator.addMonths(_saleDate, 1)
      : null;

  String? _error;

  @override
  void dispose() {
    _commissionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    final notes = _notesController.text.trim();
    context.read<ClientOrderActionsBloc>().add(
          ConvertClientOrderEvent(
            widget.order.id,
            ConvertOrderRequest(
              warehouseId: _warehouseId!,
              treasuryId: _treasuryId!,
              representativeId: _representativeId,
              representativeCommissionPercent: widget.canAssign
                  ? AppFormat.parseNumber(_commissionController.text)
                  : null,
              dateOfSale: _saleDate,
              firstInstallmentDate: _firstInstallmentDate,
              notes: notes.isEmpty ? null : notes,
            ),
          ),
        );
  }

  void _onAction(BuildContext context, ClientOrderActionsState state) {
    switch (state.status) {
      case Status.success:
        final ids = state.metadata['contractIds'];
        Navigator.of(context).pop(ids is List<int> ? ids : const <int>[]);
      case Status.failure:
        setState(() => _error = state.errorMessage ?? 'common.error'.tr());
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientOrderActionsBloc, ClientOrderActionsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.data == ClientOrderAction.convert &&
          current.metadata['orderId'] == widget.order.id,
      listener: _onAction,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: context.screenHeight * 0.9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSheetHeader(
                title: 'client_orders.convert_title'.tr(),
                subtitle: 'client_orders.convert_sub'.tr(
                  namedArgs: {
                    'name': widget.order.clientName,
                    'n': '${widget.order.items.length}',
                  },
                ),
              ),
              Flexible(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14.h,
                      children: _fields(),
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: BlocSelector<ClientOrderActionsBloc,
                      ClientOrderActionsState, bool>(
                    selector: (state) => state.status == Status.loading,
                    builder: (context, loading) => AppSubmitButton(
                      label: 'client_orders.convert'.tr(),
                      icon: Icons.receipt_long_outlined,
                      loading: loading,
                      onPressed: _submit,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => [
        LookupPickerField(
          label: 'contracts.warehouse',
          type: LookupType.warehouses,
          icon: Icons.warehouse_outlined,
          selectedId: _warehouseId,
          required: true,
          helperText: 'client_orders.warehouse_hint'.tr(),
          onSelected: (item) => setState(() => _warehouseId = item?.id),
        ),
        LookupPickerField(
          label: 'contracts.treasury',
          type: LookupType.treasuries,
          icon: Icons.account_balance_outlined,
          selectedId: _treasuryId,
          required: true,
          onSelected: (item) => setState(() => _treasuryId = item?.id),
        ),
        if (widget.canAssign) ...[
          LookupPickerField(
            label: 'contracts.representative',
            type: LookupType.representatives,
            icon: Icons.person_outline,
            selectedId: _representativeId,
            fallbackName: 'contracts.management'.tr(),
            onSelected: (item) =>
                setState(() => _representativeId = item?.id ?? 0),
          ),
          AppFormField(
            label: 'contracts.commission_percent',
            controller: _commissionController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: AppInputFormatters.decimal(),
            validator: ContractFormValidators.optionalPercent,
            helperText: 'contracts.commission_hint'.tr(),
          ),
        ],
        DatePickerField(
          label: 'contracts.sale_date',
          value: _saleDate,
          required: true,
          onChanged: (date) => setState(() => _saleDate = date),
        ),
        if (widget.order.hasInstallmentItems)
          DatePickerField(
            label: 'contracts.first_installment',
            value: _firstInstallmentDate,
            required: true,
            firstDate: _saleDate,
            validator: (date) =>
                ContractFormValidators.notBefore(date, _saleDate),
            onChanged: (date) => setState(() => _firstInstallmentDate = date),
          ),
        AppFormField(
          label: 'contracts.notes',
          controller: _notesController,
          maxLines: 3,
        ),
        if (_error != null) _ErrorBox(message: _error!),
      ];
}

/// رسالة خطأ السيرفر جوه الـ sheet (الـ SnackBar بيبقى ورا الـ sheet).
class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18.sp, color: AppColors.error),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: AppTextTheme.caption.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
