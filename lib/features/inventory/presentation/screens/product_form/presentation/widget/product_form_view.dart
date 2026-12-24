import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../suppliers/presentation/shared/sheet_error_text.dart';
import '../../../../../models/product_model.dart';
import '../logic/product_form_bloc.dart';
import 'product_category_field.dart';
import 'product_form_submit.dart';
import 'product_image_field.dart';
import 'product_prices_fields.dart';

/// الفورم: الصورة، والاسم، والتصنيف، والأسعار (مع نسبة الربح لايف)،
/// والوصف، و Switch "منتج نشط"، وزرار الحفظ تحت.
///
/// ⚠️ التعديل بيستبدل المنتج كله، فكل الحقول بتتبعت بقيمها الحالية،
/// والصورة بس لو اتختارت جديدة.
class ProductFormView extends StatefulWidget {
  const ProductFormView({super.key, this.initial});

  final Product? initial;

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final _formKey = GlobalKey<FormState>();
  late final Product? _p = widget.initial;
  late final _name = TextEditingController(text: _p?.name ?? '');
  late final _description = TextEditingController(text: _p?.description ?? '');
  late final _purchase = TextEditingController(
    text: AppFormat.editable(_p?.purchasePrice),
  );
  late final _selling = TextEditingController(
    text: AppFormat.editable(_p?.sellingPrice),
  );
  late bool _isActive = _p?.isActive ?? true;
  late int? _categoryId = _p?.categoryId;
  late String? _categoryName = _p?.categoryName;
  File? _image;

  bool get _isEdit => _p != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _purchase.dispose();
    _selling.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<ProductFormBloc>().add(
      SaveProductEvent(
        ProductFormRequest(
          name: _name.text,
          description: _description.text,
          purchasePrice: AppFormat.parseNumber(_purchase.text) ?? 0,
          sellingPrice: AppFormat.parseNumber(_selling.text) ?? 0,
          isActive: _isActive,
          categoryId: _categoryId,
          image: _image,
        ),
        productId: _p?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hPadding = context.contentHorizontalPadding(16.w);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 12.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14.h,
                children: [
                  ProductImageField(
                    image: _image,
                    imageUrl: _p?.imageUrl,
                    onPicked: (file) => setState(() => _image = file),
                  ),
                  AppFormField(
                    label: 'products.name',
                    controller: _name,
                    required: true,
                    prefixIcon: Icons.inventory_2_outlined,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        ProductFormRequest.nameMaxLength,
                      ),
                    ],
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'common.required_field'.tr()
                        : null,
                  ),
                  ProductCategoryField(
                    selectedId: _categoryId,
                    fallbackName: _categoryName,
                    onChanged: (c) => setState(() {
                      _categoryId = c?.id;
                      _categoryName = c?.name;
                    }),
                  ),
                  ProductPricesFields(
                    purchase: _purchase,
                    selling: _selling,
                    isEdit: _isEdit,
                  ),
                  AppFormField(
                    label: 'products.description',
                    controller: _description,
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        ProductFormRequest.descriptionMaxLength,
                      ),
                    ],
                  ),
                  _ActiveSwitch(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                  ),
                  const SheetErrorText<ProductFormBloc, ProductFormState>(),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              hPadding,
              8.h,
              hPadding,
              12.h,
            ),
            child: ProductFormSubmit(onSubmit: _submit),
          ),
        ),
      ],
    );
  }
}

class _ActiveSwitch extends StatelessWidget {
  const _ActiveSwitch({required this.value, required this.onChanged});

  final bool value;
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
      child: Row(
        children: [
          Expanded(
            child: Text(
              'products.is_active'.tr(),
              style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.mainAppColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
