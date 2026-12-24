import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../suppliers/presentation/shared/sheet_error_text.dart';
import '../../models/warehouse_model.dart';
import 'logic/warehouse_form_bloc.dart';

/// محتوى شيت المخزن: الاسم (مطلوب، 200 حرف) والموقع (500 حرف) و Switch
/// "نشط".
///
/// ⚠️ التعديل بيستبدل المخزن كله، فالتلات حقول بيتبعتوا دايماً. لو
/// المستخدم قفل "نشط" بيظهر تحته إن المخزن هيختفي من الاختيارات الجديدة.
class WarehouseFormView extends StatefulWidget {
  const WarehouseFormView({super.key, this.warehouse});

  final Warehouse? warehouse;

  @override
  State<WarehouseFormView> createState() => _WarehouseFormViewState();
}

class _WarehouseFormViewState extends State<WarehouseFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _location;
  late bool _isActive;

  bool get _isEdit => widget.warehouse != null;

  @override
  void initState() {
    super.initState();
    final w = widget.warehouse;
    _name = TextEditingController(text: w?.name ?? '');
    _location = TextEditingController(text: w?.location ?? '');
    _isActive = w?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().isEmpty) return 'warehouses.name_required'.tr();
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<WarehouseFormBloc>().add(
      SaveWarehouseEvent(
        WarehouseFormRequest(
          name: _name.text,
          location: _location.text,
          isActive: _isActive,
        ),
        warehouseId: widget.warehouse?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WarehouseFormBloc, WarehouseFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        final saved = state.data;
        if (state.status == Status.success && saved != null) {
          Navigator.of(context).pop(saved);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.isTablet ? 600 : double.infinity,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSheetHeader(
                  title: (_isEdit ? 'warehouses.edit' : 'warehouses.add').tr(),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      16.w,
                      0,
                      16.w,
                      16.h,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14.h,
                        children: [
                          AppFormField(
                            label: 'warehouses.name',
                            controller: _name,
                            required: true,
                            validator: _validateName,
                            prefixIcon: Icons.warehouse_outlined,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(
                                WarehouseFormRequest.nameMaxLength,
                              ),
                            ],
                          ),
                          AppFormField(
                            label: 'warehouses.location',
                            controller: _location,
                            prefixIcon: Icons.location_on_outlined,
                            maxLines: 2,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(
                                WarehouseFormRequest.locationMaxLength,
                              ),
                            ],
                          ),
                          _ActiveSwitch(
                            value: _isActive,
                            // التحذير يظهر لما مخزن نشط يتقفل بس.
                            showWarning:
                                !_isActive &&
                                (widget.warehouse?.isActive ?? true),
                            onChanged: (v) => setState(() => _isActive = v),
                          ),
                          const SheetErrorText<
                            WarehouseFormBloc,
                            WarehouseFormState
                          >(),
                          BlocBuilder<WarehouseFormBloc, WarehouseFormState>(
                            buildWhen: (p, c) => p.status != c.status,
                            builder: (context, state) => AppSubmitButton(
                              label: 'common.save'.tr(),
                              loading:
                                  state.status == Status.loading ||
                                  state.status == Status.success,
                              onPressed: _submit,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveSwitch extends StatelessWidget {
  const _ActiveSwitch({
    required this.value,
    required this.showWarning,
    required this.onChanged,
  });

  final bool value;
  final bool showWarning;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 4.h, 6.w, 4.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'warehouses.active'.tr(),
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch.adaptive(
                value: value,
                activeTrackColor: AppColors.mainAppColor,
                onChanged: onChanged,
              ),
            ],
          ),
          if (showWarning)
            Padding(
              padding: EdgeInsetsDirectional.only(bottom: 8.h, end: 8.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16.sp,
                    color: AppColors.warning,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      'warehouses.deactivate_hint'.tr(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
