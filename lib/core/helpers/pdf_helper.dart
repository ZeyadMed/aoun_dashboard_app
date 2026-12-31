part of "helpers.dart";

/// أساسيات ملفات الـ PDF: الخط العربي، شكل الصفحة، الجداول، والمشاركة.
///
/// الـ PDF ورقة A4 مقاساتها بالـ point، فمفيش `.sp`/`.w` هنا، ومش بيقرا
/// ثيم التطبيق: الخط بيتحمّل من الـ assets والألوان من [AppPdfStyle].
abstract final class AppPdf {
  const AppPdf._();

  static const String _regularFont =
      'assets/fonts/Alexandria/static/Alexandria-Regular.ttf';
  static const String _boldFont =
      'assets/fonts/Alexandria/static/Alexandria-Bold.ttf';

  static pw.ThemeData? _theme;

  /// الخطوط بتتقري مرة واحدة. لو القراية فشلت، المرة الجاية بتحاول تاني.
  static Future<pw.ThemeData> _loadTheme() async {
    final cached = _theme;
    if (cached != null) return cached;

    // ورا بعض مش `Future.wait`: الـ bundle ممكن يرجّع `SynchronousFuture`
    // (زي في الـ tests)، و`Future.wait` بيرجّع معاها ليستة فاضية.
    final regular = await rootBundle.load(_regularFont);
    final bold = await rootBundle.load(_boldFont);
    return _theme = pw.ThemeData.withFont(
      base: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
    );
  }

  /// صفحة A4 من اليمين للشمال بخط التطبيق.
  static Future<pw.PageTheme> pageTheme() async => pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 28),
        textDirection: pw.TextDirection.rtl,
        theme: await _loadTheme(),
      );

  /// أقصى عدد صفحات لـ `pw.MultiPage` — الافتراضي 20 وبيرمي exception لو
  /// الجدول أطول.
  static const int maxPages = 2000;

  /// رأس الملف: العنوان وتحته اسم التطبيق ووقت التجهيز.
  static pw.Widget header(String title) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: AppPdfStyle.title),
          pw.SizedBox(height: 4),
          pw.Text(
            '${'app.name'.tr()} · ${AppFormat.dateTime(DateTime.now())}',
            style: AppPdfStyle.caption,
          ),
        ],
      );

  /// لون من [AppColors] بصيغة الـ PDF.
  static PdfColor color(Color color) => PdfColor.fromInt(color.toARGB32());

  /// آخر كل صفحة: اسم التطبيق و"صفحة 1 من 3".
  static pw.Widget pageFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: AppPdfStyle.border, width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('app.name'.tr(), style: AppPdfStyle.caption),
          pw.Text(
            'common.pdf_page'.tr(
              namedArgs: {
                'page': '${context.pageNumber}',
                'pages': '${context.pagesCount}',
              },
            ),
            style: AppPdfStyle.caption,
          ),
        ],
      ),
    );
  }

  /// عنوان قسم بشرطة بلون التطبيق.
  static pw.Widget sectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 8),
      child: pw.Row(
        children: [
          pw.Container(width: 3, height: 12, color: AppPdfStyle.primary),
          pw.SizedBox(width: 6),
          pw.Text(title, style: AppPdfStyle.section),
        ],
      ),
    );
  }

  /// أزواج (العنوان، القيمة) في عمودين.
  static pw.Widget fieldsGrid(List<(String, String)> fields) {
    pw.Widget field((String, String) field) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(field.$1, style: AppPdfStyle.label),
            pw.SizedBox(height: 2),
            pw.Text(field.$2, style: AppPdfStyle.value),
          ],
        );

    return pw.Column(
      children: [
        for (var i = 0; i < fields.length; i += 2)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(child: field(fields[i])),
                pw.SizedBox(width: 16),
                pw.Expanded(
                  child: i + 1 < fields.length
                      ? field(fields[i + 1])
                      : pw.SizedBox(),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// ملاحظات لخلية جدول: سطر واحد متصل، و`-` لو فاضية.
  ///
  /// الصف في `pw.Table` مبيتقسمش على صفحتين، فالنص الطويل جداً بيتقص عشان
  /// ميبقاش أطول من الصفحة.
  static String notes(String? value, {int max = 600}) {
    final text = (value ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return '-';
    return text.length <= max ? text : '${text.substring(0, max)}…';
  }

  /// نص خلية في [table].
  static pw.Widget cell(String text, {PdfColor? color, bool bold = false}) {
    final style = bold ? AppPdfStyle.cellBold : AppPdfStyle.cell;
    return pw.Text(
      text,
      style: color == null ? style : style.copyWith(color: color),
    );
  }

  /// جدول بصف عناوين بيتكرر لو الجدول كمّل في صفحة جديدة.
  ///
  /// `pw.Table` بيرص الأعمدة من الشمال دايماً حتى في RTL، فكل صف بيتعكس
  /// هنا عشان أول عمود يبقى على اليمين. [rows] بنفس ترتيب [columns].
  static pw.Widget table({
    required List<AppPdfColumn> columns,
    required List<List<pw.Widget>> rows,
  }) {
    final last = columns.length - 1;

    List<pw.Widget> cells(List<pw.Widget> children) => [
          for (var i = last; i >= 0; i--)
            pw.Container(
              alignment: columns[i].alignment,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 5,
              ),
              child: children[i],
            ),
        ];

    return pw.Table(
      // المفاتيح بترقيم الأعمدة بعد العكس.
      columnWidths: {
        for (var i = 0; i <= last; i++)
          last - i: pw.FlexColumnWidth(columns[i].flex),
      },
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: AppPdfStyle.border, width: 0.5),
        bottom: pw.BorderSide(color: AppPdfStyle.border, width: 0.5),
      ),
      children: [
        pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(color: AppPdfStyle.primaryLight),
          children: cells([
            for (final column in columns) cell(column.title, bold: true),
          ]),
        ),
        for (final (index, row) in rows.indexed)
          pw.TableRow(
            decoration: index.isOdd
                ? pw.BoxDecoration(color: AppPdfStyle.zebra)
                : null,
            children: cells(row),
          ),
      ],
    );
  }

  /// بيفتح قايمة المشاركة بتاعة الجهاز بالملف، وبيرجّع `false` لو فشل.
  ///
  /// [origin] مكان الزرار على الشاشة: الآيباد بيعرض القايمة جنبه.
  static Future<bool> share(
    Uint8List bytes, {
    required String fileName,
    Rect? origin,
  }) async {
    try {
      return await Printing.sharePdf(
        bytes: bytes,
        filename: fileName,
        bounds: origin,
      );
    } on Exception catch (error) {
      loggerError('PDF share failed: $error');
      return false;
    }
  }
}

/// عمود في [AppPdf.table].
class AppPdfColumn {
  const AppPdfColumn(
    this.title, {
    this.flex = 1,
    this.alignment = pw.Alignment.center,
  });

  final String title;

  /// العرض بالنسبة لباقي الأعمدة.
  final double flex;

  final pw.AlignmentGeometry alignment;
}

/// ألوان وخطوط ملفات الـ PDF. الألوان من [AppColors] والمقاسات بالـ point.
abstract final class AppPdfStyle {
  const AppPdfStyle._();

  static final PdfColor primary = AppPdf.color(AppColors.mainAppColor);
  static final PdfColor primaryLight = AppPdf.color(AppColors.mainLight);
  static final PdfColor text = AppPdf.color(AppColors.textPrimary);
  static final PdfColor muted = AppPdf.color(AppColors.textSecondary);
  static final PdfColor border = AppPdf.color(AppColors.border);
  static final PdfColor zebra = AppPdf.color(AppColors.bgPrimary);

  static final pw.TextStyle title = pw.TextStyle(
    fontSize: 16,
    fontWeight: pw.FontWeight.bold,
    color: text,
  );
  static final pw.TextStyle section = pw.TextStyle(
    fontSize: 11,
    fontWeight: pw.FontWeight.bold,
    color: text,
  );
  static final pw.TextStyle label = pw.TextStyle(fontSize: 8, color: muted);
  static final pw.TextStyle value = pw.TextStyle(
    fontSize: 10,
    fontWeight: pw.FontWeight.bold,
    color: text,
  );
  static final pw.TextStyle caption = pw.TextStyle(fontSize: 8, color: muted);
  static final pw.TextStyle cell = pw.TextStyle(fontSize: 8.5, color: text);
  static final pw.TextStyle cellBold = pw.TextStyle(
    fontSize: 8.5,
    fontWeight: pw.FontWeight.bold,
    color: text,
  );
}
