import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/http/failure.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/category_model.dart';
import 'logic/category_form_bloc.dart';

/// BottomSheet إضافة تصنيف ([category] = `null`) أو تعديله.
///
/// بترجع التصنيف بعد الحفظ (عشان فورم المنتج يختاره)، و`null` لو اتقفلت.
abstract final class CategoryFormSheet {
  const CategoryFormSheet._();

  static Future<ProductCategory?> show(
    BuildContext context, {
    ProductCategory? category,
  }) async {
    final saved = await showModalBottomSheet<ProductCategory>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<CategoryFormBloc>(
        create: (_) => getIt<CategoryFormBloc>(),
        child: _CategoryFormView(category: category),
      ),
    );

    if (saved != null && context.mounted) {
      AppSnack.success(
        context,
        (category == null ? 'categories.created' : 'categories.updated').tr(),
      );
    }
    return saved;
  }
}

/// الاسم بس. أخطاء السيرفر (400 "الاسم مطلوب."، و409 "يوجد تصنيف بنفس
/// الاسم...") بتظهر **تحت الحقل نفسه** مش في SnackBar.
class _CategoryFormView extends StatefulWidget {
  const _CategoryFormView({this.category});

  final ProductCategory? category;

  @override
  State<_CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends State<_CategoryFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.category?.name ?? '',
  );

  /// رسالة السيرفر — بتتمسح أول ما المستخدم يعدّل الاسم.
  String? _serverError;

  bool get _isEdit => widget.category != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<CategoryFormBloc>().add(
      SaveCategoryEvent(_name.text, categoryId: widget.category?.id),
    );
  }

  void _onState(BuildContext context, CategoryFormState state) {
    final saved = state.data;
    if (state.status == Status.success && saved != null) {
      Navigator.of(context).pop(saved);
    } else if (state.status == Status.failure) {
      setState(() => _serverError = _fieldMessage(state.failure));
      _formKey.currentState!.validate();
    }
  }

  /// أخطاء الـ 4xx بتظهر تحت الحقل، والباقي (نت مثلاً) برضه تحته عشان
  /// الـ SnackBar بيبقى ورا الشيت.
  String? _fieldMessage(Failure? failure) {
    if (failure == null) return 'common.error'.tr();
    final message = failure.message.trim();
    return message.isEmpty ? 'common.error'.tr() : message;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryFormBloc, CategoryFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: _onState,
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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSheetHeader(
                    title: (_isEdit ? 'categories.edit' : 'categories.add')
                        .tr(),
                  ),
                  Padding(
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
                            label: 'categories.name',
                            controller: _name,
                            required: true,
                            prefixIcon: Icons.category_outlined,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(
                                ProductCategory.nameMaxLength,
                              ),
                            ],
                            validator: (value) {
                              if (_serverError != null) return _serverError;
                              if ((value ?? '').trim().isEmpty) {
                                return 'categories.name_required'.tr();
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
                          BlocBuilder<CategoryFormBloc, CategoryFormState>(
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
