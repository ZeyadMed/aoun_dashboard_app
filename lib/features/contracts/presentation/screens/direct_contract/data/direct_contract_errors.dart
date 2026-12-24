import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helpers/helpers.dart';

/// بيترجم رسايل السيرفر (إنجليزي) لعربي قبل ما تتعرض — **ممنوع** النص
/// الإنجليزي الخام يوصل للمستخدم.
///
/// الرسالة بتتعمل normalize (trim، lowercase، دمج المسافات، شيل التنصيص
/// والنقط في الآخر، `items[2]` → `items[]`) وبعدين بتتطابق بالظبط. لو
/// فيها عربي أصلاً بتتعرض زي ما هي، وأي حاجة مش معروفة → [fallback].
/// الرسايل المتعددة (سطر لكل خطأ) بتتترجم سطر سطر.
abstract final class DirectContractErrors {
  const DirectContractErrors._();

  static const String _prefix = 'direct_contract.server';

  static const Map<String, String> _exact = {
    'supplierinvoice.supplierid is required': 'invoice_supplier_required',
    "supplierinvoice.supplierid must match the contract's supplierid":
        'invoice_supplier_mismatch',
    'supplierinvoice.paidamount cannot be negative': 'invoice_paid_negative',
    'supplierinvoice.treasuryid is required when paidamount is greater than 0':
        'invoice_treasury_required',
    'supplierinvoice.treasuryid was not found': 'invoice_treasury_not_found',
    'supplierinvoice.paidamount cannot exceed the invoice net total':
        'invoice_paid_exceeds',
    'supplierinvoice.items[].productname is required':
        'invoice_item_name_required',
    'supplierinvoice.items[].quantity must be greater than 0':
        'invoice_item_quantity',
    'supplierinvoice.items[].unitprice cannot be negative':
        'invoice_item_price',
    'supplierinvoice.items[].discountamount must be between 0 and the line total':
        'invoice_item_discount',
    'unauthorized': 'unauthorized',
    'forbidden': 'forbidden',
  };

  static final RegExp _arabic = RegExp('[\u0600-\u06FF]');
  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _index = RegExp(r'\[\d+\]');
  static final RegExp _quotes = RegExp('["“”«»`]');
  static final RegExp _trailing = RegExp(r'[.\s]+$');
  static final RegExp _balance = RegExp(
    r"amount exceeds the available balance of\s+'([^']*)'.*available:\s*([\d.,]+)",
    caseSensitive: false,
  );

  /// [fallback] مترجم جاهز.
  static String translate(String? raw, {required String fallback}) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return fallback;
    if (_arabic.hasMatch(text)) return text;

    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) => _line(line) ?? fallback)
        .toSet();
    return lines.join('\n');
  }

  static String? _line(String line) {
    if (_arabic.hasMatch(line)) return line;

    final balance = _balance.firstMatch(line);
    if (balance != null) {
      final available = num.tryParse(balance.group(2)!.replaceAll(',', ''));
      return '$_prefix.balance_exceeded'.tr(
        namedArgs: {
          'name': balance.group(1)!,
          'amount': AppFormat.number(available),
        },
      );
    }

    final normalized = normalize(line);
    final key = _exact[normalized];
    if (key != null) return '$_prefix.$key'.tr();
    if (normalized.contains('unique') || normalized.contains('duplicate')) {
      return '$_prefix.duplicate'.tr();
    }
    return null;
  }

  static String normalize(String text) => text
      .trim()
      .toLowerCase()
      .replaceAll(_spaces, ' ')
      .replaceAll(_quotes, '')
      .replaceAll(_trailing, '')
      .replaceAll(_index, '[]');
}
