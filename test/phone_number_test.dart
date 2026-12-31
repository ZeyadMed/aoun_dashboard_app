import 'package:aoun_dashboard_app/core/helpers/helpers.dart';
import 'package:aoun_dashboard_app/core/helpers/validators.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('validator: مصري محلي أو دولي بكود الدولة', () {
    for (final ok in [
      '01012345678',
      '+966512345678',
      '00966512345678',
      '+96550123456',
      '+201012345678',
    ]) {
      expect(Validators.phoneNumberValidator(ok), isNull, reason: ok);
    }
    for (final bad in [
      '',
      '0101234567',
      '01312345678',
      '966512345678',
      '+2010123',
      '+0966512345678',
      '+123',
      '+',
    ]) {
      expect(Validators.phoneNumberValidator(bad), isNotNull, reason: bad);
    }
  });

  test('whatsappNumber', () {
    const cases = {
      '01012345678': '201012345678',
      '1012345678': '201012345678',
      '201012345678': '201012345678',
      '+201012345678': '201012345678',
      '+966 51 234 5678': '966512345678',
      '00966512345678': '966512345678',
      '966512345678': '966512345678',
      '+96550123456': '96550123456',
      '٠١٠١٢٣٤٥٦٧٨': '201012345678',
      '': '',
    };
    cases.forEach((input, expected) {
      expect(AppFormat.whatsappNumber(input), expected, reason: input);
    });
  });

  test('PhoneInputFormatter بينضّف اللصق والأرقام العربية', () {
    String type(String text) {
      var value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      for (final f in AppInputFormatters.phone()) {
        value = f.formatEditUpdate(TextEditingValue.empty, value);
      }
      expect(value.selection.end, value.text.length);
      return value.text;
    }

    expect(type('+966 51-234 5678'), '+966512345678');
    expect(type('\u202A+966512345678\u202C'), '+966512345678');
    expect(type('٠١٠١٢٣٤٥٦٧٨'), '01012345678');
    expect(type('010+123'), '010123');
  });
}
