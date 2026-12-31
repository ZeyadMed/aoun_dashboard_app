import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/presentation/widget/direct_contract_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DirectContractController c;

  setUp(() => c = DirectContractController(isAdmin: true, clientId: 12));
  tearDown(() => c.dispose());

  void fillInvoice() {
    final form = c.invoiceForm!..setSupplier(9);
    form.lines.first
      ..name.text = 'ثلاجة'
      ..quantity.text = '2'
      ..unitPrice.text = '5000';
  }

  group('العقد المباشر: خطوة حفظ واحدة', () {
    test('الفاتورة بتتنقل للعقد لايف من غير اعتماد', () {
      fillInvoice();
      expect(c.supplierId, 9);
      expect(c.items.single.productName, 'ثلاجة');
      expect(c.items.single.quantity, 2);
      expect(c.invoiceDraft?.grandTotal, 10000);
    });

    test('مينفعش تعدّي الأصناف بفاتورة ناقصة', () {
      c.goTo(DirectContractStep.items.index);
      expect(c.next(), isNotNull);
      expect(c.step, DirectContractStep.items);
      expect(c.invoiceDraft, isNull);

      fillInvoice();
      expect(c.next(), isNull);
      expect(c.step, DirectContractStep.payment);
    });

    test('مدفوع من غير خزنة بيمنع الحفظ ويرجّع لخطوة الأصناف', () {
      fillInvoice();
      c.invoiceForm!.paid.text = '100';
      expect(c.validateAll()?.step, DirectContractStep.items);
      c.invoiceForm!.setTreasury(3);
      expect(c.validateAll()?.step, isNot(DirectContractStep.items));
    });

    test('الطلب فيه العقد والفاتورة مع بعض', () {
      fillInvoice();
      c
        ..setTreasury(3)
        ..downPayment.text = '0'
        ..cashPrice.text = '12000';
      expect(c.validateAll(), isNull);
      final json = c.toRequest().toJson();
      expect(json['clientId'], 12);
      expect(json['supplierInvoice'], isA<Map<String, dynamic>>());
      expect(json['supplierId'], 9);
    });

    test('سعر الكاش بيمشي مع الفاتورة لحد ما المستخدم يكتبه', () {
      fillInvoice();
      c
        ..goTo(DirectContractStep.items.index)
        ..goTo(DirectContractStep.payment.index);
      expect(c.cashPriceValue, 10000);

      c.goTo(DirectContractStep.items.index);
      c.invoiceForm!.lines.first.unitPrice.text = '6000';
      c.goTo(DirectContractStep.payment.index);
      expect(c.cashPriceValue, 12000);

      c.cashPrice.text = '15000';
      c.goTo(DirectContractStep.items.index);
      c.invoiceForm!.lines.first.unitPrice.text = '7000';
      c.goTo(DirectContractStep.payment.index);
      expect(c.cashPriceValue, 15000);
    });

    test('تاريخ الفاتورة بيمشي مع تاريخ البيع لحد ما يتغيّر', () {
      c.setDateOfSale(DateTime(2026, 5, 1));
      expect(c.invoiceForm!.invoiceDate, DateTime(2026, 5));
      c.invoiceForm!.setDate(DateTime(2026, 4, 20));
      c.setDateOfSale(DateTime(2026, 6, 1));
      expect(c.invoiceForm!.invoiceDate, DateTime(2026, 4, 20));
    });
  });
}
