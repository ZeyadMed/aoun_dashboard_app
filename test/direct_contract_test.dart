import 'package:aoun_dashboard_app/core/enum/app_enums.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/data/direct_contract_errors.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/data/direct_contract_math.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/data/direct_contract_model_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sale = DateTime(2026, 12, 24);
  const items = [
    DirectContractItem(productName: ' ثلاجة ', purchasePrice: 9000),
  ];

  DirectContractRequest request({
    PaymentType type = PaymentType.deferred,
    int? representativeId,
    SupplierInvoiceDraft? invoice,
    int? supplierId,
  }) =>
      DirectContractRequest(
        clientId: 12,
        items: items,
        paymentType: type,
        dateOfSale: sale,
        cashPrice: 12000,
        treasuryId: 3,
        downPayment: 2000,
        profitRate: 20,
        installmentsCount: 12,
        installmentAmount: 1000,
        firstInstallmentDate: DateTime(2027, 1, 24),
        representativeId: representativeId,
        representativeCommissionPercent: 2.5,
        includeCommission: true,
        supplierId: supplierId,
        supplierInvoice: invoice,
      );

  group('payload', () {
    test('الكاش مبيبعتش حقول الآجل', () {
      final json = request(type: PaymentType.cash).toJson();
      expect(json['paymentType'], 2);
      for (final key in [
        'profitRate',
        'installmentsCount',
        'installmentAmount',
        'paymentFrequency',
        'isCustomInstallmentAmount',
      ]) {
        expect(json.containsKey(key), isFalse, reason: key);
      }
      expect(json['downPayment'], 2000);
    });

    test('الآجل: رقم 1 والحقول موجودة، والـ custom بيتشال لو false', () {
      final json = request().toJson();
      expect(json['paymentType'], 1);
      expect(json['paymentFrequency'], 'Monthly');
      expect(json.containsKey('isCustomInstallmentAmount'), isFalse);
    });

    test('representativeId الفاضي/0 بيتشال ومعاه النسبة', () {
      for (final rep in [null, 0]) {
        final json = request(representativeId: rep).toJson();
        expect(json.containsKey('representativeId'), isFalse);
        expect(json.containsKey('representativeCommissionPercent'), isFalse);
      }
      final json = request(representativeId: 5).toJson();
      expect(json['representativeId'], 5);
      expect(json['representativeCommissionPercent'], 2.5);
    });

    test('من غير draft: supplierInvoice مش موجود', () {
      expect(request(supplierId: 7).toJson().containsKey('supplierInvoice'),
          isFalse);
    });

    test('supplierId العقد = مورد الفاتورة', () {
      final invoice = SupplierInvoiceDraft(
        supplierId: 9,
        invoiceDate: sale,
        paidAmount: 0,
        treasuryId: 3,
        items: const [
          SupplierInvoiceLine(productName: 'x', quantity: 1, unitPrice: 10),
        ],
      );
      final json = request(supplierId: 7, invoice: invoice).toJson();
      expect(json['supplierId'], 9);
      final sent = json['supplierInvoice'] as Map<String, dynamic>;
      expect(sent['treasuryId'], isNull, reason: 'paid = 0');
    });

    test('التواريخ: الساعة 12 الضهر محلي → UTC', () {
      final json = request().toJson();
      final parsed = DateTime.parse(json['dateOfSale'] as String).toLocal();
      expect([parsed.year, parsed.month, parsed.day, parsed.hour],
          [2026, 12, 24, 12]);
      expect((json['dateOfSale'] as String).endsWith('Z'), isTrue);
    });

    test('productName بيتعمله trim', () {
      final json = request().toJson();
      expect((json['items'] as List).first['productName'], 'ثلاجة');
    });
  });

  group('الحسابات', () {
    test('القسط التلقائي', () {
      expect(
        DirectContractMath.autoInstallment(
          cashPrice: 12000,
          downPayment: 2000,
          profitRate: 20,
          installmentsCount: 12,
        ),
        1000,
      );
      expect(
        DirectContractMath.autoInstallment(
          cashPrice: 1000,
          downPayment: 1000,
          profitRate: 20,
          installmentsCount: 12,
        ),
        0,
      );
    });

    test('الملخص والقسط الأخير', () {
      final s = DirectContractMath.summary(
        isCash: false,
        cashPrice: 12000,
        downPayment: 2000,
        profitRate: 20,
        installmentsCount: 12,
        items: items,
      );
      expect(s.totalAmount, 12000);
      expect(s.grossProfit, 3000);
      expect(
        DirectContractMath.lastInstallment(
          totalAmount: s.totalAmount,
          installmentsCount: 12,
          installmentAmount: 1100,
        ),
        -100,
      );
    });

    test('صافي الفاتورة', () {
      final draft = SupplierInvoiceDraft(
        supplierId: 1,
        invoiceDate: sale,
        paidAmount: 50,
        items: const [
          SupplierInvoiceLine(
            productName: 'a',
            quantity: 2,
            unitPrice: 100,
            discountAmount: 20,
          ),
          SupplierInvoiceLine(productName: 'b', quantity: 1.5, unitPrice: 10),
        ],
      );
      expect(draft.subtotal, 215);
      expect(draft.discount, 20);
      expect(draft.grandTotal, 195);
      expect(draft.remaining, 145);
    });
  });

  test('normalize رسايل السيرفر', () {
    expect(
      DirectContractErrors.normalize(
        '  SupplierInvoice.Items[2].ProductName   is required. ',
      ),
      'supplierinvoice.items[].productname is required',
    );
    // العربي بيتعرض زي ما هو.
    expect(
      DirectContractErrors.translate('العميل غير موجود', fallback: 'x'),
      'العميل غير موجود',
    );
  });

  test('PaymentType.fromApi بيقبل الأرقام والأسماء', () {
    expect(PaymentType.fromApi(1), PaymentType.deferred);
    expect(PaymentType.fromApi('2'), PaymentType.cash);
    expect(PaymentType.fromApi('Installment'), PaymentType.deferred);
    expect(PaymentType.fromApi('Cash'), PaymentType.cash);
  });
}
