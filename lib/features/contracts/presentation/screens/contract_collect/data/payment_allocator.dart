import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../models/contract_details_model.dart';

/// قسط في معاينة التوزيع: قسط رقم [sequence] بياخد [amount].
class AllocationLine extends Equatable {
  final int sequence;
  final num amount;

  /// القسط بيتسدد بالكامل بالدفعة دي.
  final bool completes;

  const AllocationLine({
    required this.sequence,
    required this.amount,
    required this.completes,
  });

  @override
  List<Object?> get props => [sequence, amount, completes];
}

/// نتيجة المعاينة.
class AllocationPreview extends Equatable {
  final List<AllocationLine> lines;

  /// اللي فاض بعد ما كل الأقساط اتملت — المبلغ أكبر من الباقي على العقد.
  final num excess;

  const AllocationPreview({this.lines = const [], this.excess = 0});

  @override
  List<Object?> get props => [lines, excess];
}

/// بيحسب إزاي الدفعة هتتوزّع على الأقساط — **نفس منطق السيرفر**: بالترتيب،
/// وكل قسط يكمل الأول قبل اللي بعده.
///
/// المعاينة للعرض بس؛ التوزيع الفعلي بيرجع من السيرفر في `allocations`.
/// الحساب بالقروش (أعداد صحيحة) عشان أخطاء الكسور العشرية.
abstract final class PaymentAllocator {
  const PaymentAllocator._();

  /// دفعة جديدة: بتكمّل الباقي من الأقساط بالترتيب.
  static AllocationPreview forNew(
    List<ContractInstallment> installments,
    num amount,
  ) {
    var left = _cents(amount);
    final lines = <AllocationLine>[];

    for (final installment in _ordered(installments)) {
      if (left <= 0) break;
      final remaining = _cents(installment.remaining);
      if (remaining <= 0) continue;

      final take = math.min(left, remaining);
      lines.add(
        AllocationLine(
          sequence: installment.sequence,
          amount: take / 100,
          completes: take == remaining,
        ),
      );
      left -= take;
    }

    return AllocationPreview(lines: lines, excess: left / 100);
  }

  /// تعديل دفعة: السيرفر بيعيد توزيع **كل** دفعات التحصيل من الأول
  /// بترتيب التاريخ، فبنعمل نفس المحاكاة ونطلّع نصيب الدفعة [voucherId].
  ///
  /// [date] `null` = التاريخ مش هيتغيّر.
  static AllocationPreview forEdit({
    required List<ContractInstallment> installments,
    required List<ContractPayment> payments,
    required int voucherId,
    required num amount,
    DateTime? date,
  }) {
    final slots = [
      for (final installment in _ordered(installments))
        _Slot(installment.sequence, _cents(installment.dueAmount)),
    ];

    final entries = <_Entry>[
      for (final payment in payments)
        if (payment.kind == ContractPaymentKind.installment)
          payment.id == voucherId
              ? _Entry(payment.id, date ?? payment.date, _cents(amount))
              : _Entry(payment.id, payment.date, _cents(payment.amount)),
    ];
    if (!entries.any((e) => e.id == voucherId)) {
      entries.add(_Entry(voucherId, date, _cents(amount)));
    }
    // نفس التاريخ → الأقدم في الإنشاء (رقم السند الأصغر) الأول.
    entries.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });

    final lines = <AllocationLine>[];
    var excess = 0;
    var index = 0;

    for (final entry in entries) {
      var left = entry.cents;
      while (left > 0 && index < slots.length) {
        final slot = slots[index];
        final take = math.min(left, slot.left);
        slot.left -= take;
        left -= take;

        if (entry.id == voucherId && take > 0) {
          lines.add(
            AllocationLine(
              sequence: slot.sequence,
              amount: take / 100,
              completes: slot.left == 0,
            ),
          );
        }
        if (slot.left == 0) index++;
      }
      if (entry.id == voucherId) excess = left;
    }

    return AllocationPreview(lines: lines, excess: excess / 100);
  }

  static List<ContractInstallment> _ordered(List<ContractInstallment> list) =>
      [...list]..sort((a, b) => a.sequence.compareTo(b.sequence));

  static int _cents(num value) => (value * 100).round();
}

class _Slot {
  _Slot(this.sequence, this.left);

  final int sequence;
  int left;
}

class _Entry {
  _Entry(this.id, DateTime? date, this.cents)
      : date = date ?? DateTime.fromMillisecondsSinceEpoch(0);

  final int id;
  final DateTime date;
  final int cents;
}
