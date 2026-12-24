import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../treasury/models/voucher_model.dart';
import '../../models/statement_models.dart';
import 'logic/classification_actions_bloc.dart';
import 'sheet_frame.dart';

/// BottomSheet إضافة تصنيف رأس مال ([classification] = `null`) أو تعديله.
///
/// بترجع التصنيف بعد الحفظ (عشان فورم الإيداع/السحب يختاره)، و`null` لو
/// اتقفلت.
abstract final class ClassificationFormSheet {
  const ClassificationFormSheet._();

  static Future<CapitalClassification?> show(
    BuildContext context, {
    CapitalClassification? classification,
  }) async {
    final saved = await showModalBottomSheet<CapitalClassification>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<ClassificationActionsBloc>(
        create: (_) => getIt<ClassificationActionsBloc>(),
        child: _ClassificationFormView(classification: classification),
      ),
    );

    if (saved != null && context.mounted) {
      AppSnack.success(
        context,
        (classification == null
                ? 'shareholders.classification_created'
                : 'shareholders.classification_updated')
            .tr(),
      );
    }
    return saved;
  }
}

/// الاسم والملاحظات. أخطاء السيرفر ("اسم التصنيف مطلوب."، "يوجد تصنيف
/// بنفس الاسم بالفعل.") بتظهر تحت الاسم.
class _ClassificationFormView extends StatefulWidget {
  const _ClassificationFormView({this.classification});

  final CapitalClassification? classification;

  @override
  State<_ClassificationFormView> createState() =>
      _ClassificationFormViewState();
}

class _ClassificationFormViewState extends State<_ClassificationFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.classification?.name ?? '',
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.classification?.notes ?? '',
  );

  /// رسالة السيرفر — بتتمسح أول ما المستخدم يعدّل الاسم.
  String? _serverError;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<ClassificationActionsBloc>().add(
      SaveClassificationEvent(
        ClassificationRequest(name: _name.text, notes: _notes.text),
        id: widget.classification?.id,
      ),
    );
  }

  void _onState(BuildContext context, ClassificationActionsState state) {
    final bloc = context.read<ClassificationActionsBloc>();
    if (state.status == Status.success) {
      Navigator.of(context).pop(bloc.saved);
    } else if (state.status == Status.failure) {
      final message = state.errorMessage?.trim() ?? '';
      setState(
        () => _serverError = message.isEmpty ? 'common.error'.tr() : message,
      );
      _formKey.currentState!.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClassificationActionsBloc, ClassificationActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: _onState,
      child: SheetFrame(
        formKey: _formKey,
        title:
            (widget.classification == null
                    ? 'shareholders.add_classification'
                    : 'shareholders.edit_classification')
                .tr(),
        children: [
          AppFormField(
            label: 'shareholders.classification_name',
            controller: _name,
            required: true,
            prefixIcon: Icons.category_outlined,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                ClassificationRequest.nameMaxLength,
              ),
            ],
            validator: (value) {
              if (_serverError != null) return _serverError;
              if ((value ?? '').trim().isEmpty) {
                return 'shareholders.classification_name_required'.tr();
              }
              return null;
            },
            onChanged: (_) {
              if (_serverError != null) {
                setState(() => _serverError = null);
                _formKey.currentState!.validate();
              }
            },
          ),
          AppFormField(
            label: 'shareholders.notes',
            controller: _notes,
            maxLines: 2,
            prefixIcon: Icons.notes_outlined,
          ),
          BlocBuilder<ClassificationActionsBloc, ClassificationActionsState>(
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
    );
  }
}
