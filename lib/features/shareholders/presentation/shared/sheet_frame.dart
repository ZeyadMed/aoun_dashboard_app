import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// إطار شيتات الموديول: بتطلع فوق الكيبورد، وعرضها 600 بالكتير على
/// التابلت، والرأس ثابت والمحتوى بيتسكرول.
class SheetFrame extends StatelessWidget {
  const SheetFrame({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.formKey,
  });

  /// نصوص مترجمة جاهزة.
  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// لو موجود المحتوى بيتلف في `Form`.
  final GlobalKey<FormState>? formKey;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: children,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
              AppSheetHeader(title: title, subtitle: subtitle),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
                  child: formKey == null
                      ? body
                      : Form(key: formKey, child: body),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// اختيار إجراء على عنصر (تعديل / حذف) في BottomSheet صغير.
enum EntryAction { edit, delete }

abstract final class EntryActionsSheet {
  const EntryActionsSheet._();

  /// [title] و[subtitle] نصوص مترجمة جاهزة. بيرجع `null` لو اتقفل.
  static Future<EntryAction?> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    required String editLabel,
    required String deleteLabel,
  }) => showModalBottomSheet<EntryAction>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(title: title, subtitle: subtitle),
          ListTile(
            leading: Icon(Icons.edit_outlined, size: 22.sp),
            title: Text(editLabel),
            onTap: () => Navigator.of(sheetContext).pop(EntryAction.edit),
          ),
          ListTile(
            leading: Icon(
              Icons.delete_outline,
              size: 22.sp,
              color: Theme.of(sheetContext).colorScheme.error,
            ),
            title: Text(
              deleteLabel,
              style: TextStyle(color: Theme.of(sheetContext).colorScheme.error),
            ),
            onTap: () => Navigator.of(sheetContext).pop(EntryAction.delete),
          ),
          SizedBox(height: 8.h),
        ],
      ),
    ),
  );
}
