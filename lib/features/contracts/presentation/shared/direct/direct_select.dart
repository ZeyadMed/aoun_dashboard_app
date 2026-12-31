import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/extensions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import 'direct_fields.dart';

/// اختيار في القايمة: الاسم + hint رمادي صغير (موبايل العميل، "مشتركة"
/// للخزنة).
class DirectOption {
  final int id;
  final String label;
  final String? hint;

  const DirectOption({required this.id, required this.label, this.hint});
}

/// حقل اختيار بـ bottom sheet فيه بحث فوق وليستة تحت.
class DirectSelectField extends StatelessWidget {
  const DirectSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.selectedId,
    required this.onSelected,
    required this.placeholder,
    required this.searchHint,
    this.fallbackName,
    this.required = false,
    this.note,
    this.enabled = true,
    this.errorText,
    this.noneLabel,
  });

  /// نصوص مترجمة جاهزة.
  final String label;
  final List<DirectOption> options;
  final int? selectedId;
  final ValueChanged<int?> onSelected;
  final String placeholder;
  final String searchHint;

  /// اسم القيمة المختارة لو مش موجودة في [options] (التعديل قبل التحميل).
  final String? fallbackName;
  final bool required;
  final String? note;
  final bool enabled;
  final String? errorText;

  /// لو موجود: أول اختيار في القايمة بيرجّع `null` (المندوب: "الإدارة").
  final String? noneLabel;

  String? get _selectedLabel {
    final id = selectedId;
    if (id == null) return null;
    for (final option in options) {
      if (option.id == id) return option.label;
    }
    final fallback = fallbackName?.trim();
    return fallback == null || fallback.isEmpty ? '#$id' : fallback;
  }

  @override
  Widget build(BuildContext context) {
    return DirectFieldShell(
      label: label,
      required: required,
      note: note,
      errorText: errorText,
      child: DirectSelectBox(
        value: _selectedLabel,
        placeholder: placeholder,
        enabled: enabled,
        hasError: errorText != null,
        onTap: () async {
          FocusScope.of(context).unfocus();
          final picked = await DirectSelectSheet.show(
            context,
            title: label,
            searchHint: searchHint,
            options: options,
            selectedId: selectedId,
            noneLabel: noneLabel,
          );
          if (picked != null) onSelected(picked.id);
        },
      ),
    );
  }
}

/// الـ bottom sheet نفسها. بترجع `null` لو اتقفلت من غير اختيار.
abstract final class DirectSelectSheet {
  const DirectSelectSheet._();

  static Future<({int? id})?> show(
    BuildContext context, {
    required String title,
    required String searchHint,
    required List<DirectOption> options,
    int? selectedId,
    String? noneLabel,
  }) => showModalBottomSheet<({int? id})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bgPrimary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (_) => _SheetView(
      title: title,
      searchHint: searchHint,
      options: options,
      selectedId: selectedId,
      noneLabel: noneLabel,
    ),
  );
}

class _SheetView extends StatefulWidget {
  const _SheetView({
    required this.title,
    required this.searchHint,
    required this.options,
    required this.selectedId,
    required this.noneLabel,
  });

  final String title;
  final String searchHint;
  final List<DirectOption> options;
  final int? selectedId;
  final String? noneLabel;

  @override
  State<_SheetView> createState() => _SheetViewState();
}

class _SheetViewState extends State<_SheetView> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<DirectOption> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return [
      for (final option in widget.options)
        if (option.label.toLowerCase().contains(query) ||
            (option.hint?.toLowerCase().contains(query) ?? false))
          option,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final none = widget.noneLabel;
    final showNone = none != null && _query.trim().isEmpty;

    return Padding(
      padding: EdgeInsets.only(
        bottom: context.sheetBottomInset,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 10.h),
            const AppSheetHandle(),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.h4,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: TextField(
                controller: _search,
                autofocus: widget.options.length > 8,
                onChanged: (value) => setState(() => _query = value),
                style: AppTextTheme.caption.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.textPrimary,
                ),
                decoration: directInputDecoration(hint: widget.searchHint)
                    .copyWith(
                      prefixIcon: Icon(
                        Icons.search,
                        size: 18.sp,
                        color: AppColors.textHint,
                      ),
                    ),
              ),
            ),
            SizedBox(height: 8.h),
            Flexible(
              child: filtered.isEmpty && !showNone
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: Text(
                        'direct_contract.no_results'.tr(),
                        textAlign: TextAlign.center,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    )
                  : ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.only(bottom: 16.h),
                      children: [
                        if (showNone)
                          _OptionTile(
                            label: none,
                            selected: widget.selectedId == null,
                            onTap: () => Navigator.of(context).pop((id: null)),
                          ),
                        for (final option in filtered)
                          _OptionTile(
                            label: option.label,
                            hint: option.hint,
                            selected: option.id == widget.selectedId,
                            onTap: () =>
                                Navigator.of(context).pop((id: option.id)),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.hint,
  });

  final String label;
  final String? hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(
                  fontSize: 13.sp,
                  color: selected
                      ? AppColors.mainAppColor
                      : AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (hint != null && hint.isNotEmpty) ...[
              SizedBox(width: 8.w),
              Text(
                hint,
                maxLines: 1,
                textDirection: TextDirection.ltr,
                style: AppTextTheme.caption.copyWith(
                  fontSize: 11.sp,
                  color: AppColors.textHint,
                ),
              ),
            ],
            if (selected) ...[
              SizedBox(width: 8.w),
              Icon(Icons.check, size: 18.sp, color: AppColors.mainAppColor),
            ],
          ],
        ),
      ),
    );
  }
}
