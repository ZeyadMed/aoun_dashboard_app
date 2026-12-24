import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import 'json_num.dart';

/// حالة القسط في "المستحق هذا الأسبوع" — السيرفر بيرجعها نص عربي جاهز.
enum DueInstallmentStatus {
  /// ميعاده فات (أحمر).
  late,

  /// ميعاده النهارده (برتقالي).
  due,

  /// ميعاده لسه جاي (أزرق).
  soon,
  unknown;

  /// النصوص هنا قيم الـ API زي ما بترجع بالظبط، مش نصوص UI.
  static DueInstallmentStatus fromApi(String? text) => switch (text?.trim()) {
        'متأخر' => late,
        'مستحق' => due,
        'قريب' => soon,
        _ => unknown,
      };
}

/// عنصر في `GET /api/dashboard/installments/due-this-week` (paginated).
class DueInstallment extends Equatable {
  final int installmentId;
  final int contractId;
  final int clientId;
  final String clientName;

  /// `null` لو السيرفر رجّع "Unknown" أو فاضي — بيتعرض "غير محدد".
  final String? productName;

  /// "4/12".
  final String installmentProgress;

  /// قيمة القسط ده.
  final double amount;

  /// جاهز للعرض ("21 ديسمبر") — **متعملهوش parse**.
  final String dueDate;

  /// نوع السداد بالعربي جاهز ("شهري").
  final String paymentType;

  /// إجمالي الباقي على العقد كله.
  final double remainingAmount;
  final ClientRating rating;
  final String statusText;
  final DueInstallmentStatus status;

  const DueInstallment({
    required this.installmentId,
    required this.contractId,
    required this.clientId,
    required this.clientName,
    this.productName,
    this.installmentProgress = '',
    this.amount = 0,
    this.dueDate = '',
    this.paymentType = '',
    this.remainingAmount = 0,
    this.rating = ClientRating.none,
    this.statusText = '',
    this.status = DueInstallmentStatus.unknown,
  });

  factory DueInstallment.fromJson(Map<String, dynamic> json) {
    final product = json['productName']?.toString().trim() ?? '';
    final statusText = json['statusText']?.toString() ?? '';

    return DueInstallment(
      installmentId: JsonNum.toInt(json['installmentId']),
      contractId: JsonNum.toInt(json['contractId']),
      clientId: JsonNum.toInt(json['clientId']),
      clientName: json['clientName']?.toString() ?? '',
      productName: (product.isEmpty || product.toLowerCase() == 'unknown')
          ? null
          : product,
      installmentProgress: json['installmentProgress']?.toString() ?? '',
      amount: JsonNum.toDouble(json['amount']),
      dueDate: json['dueDate']?.toString() ?? '',
      paymentType: json['paymentType']?.toString() ?? '',
      remainingAmount: JsonNum.toDouble(json['remainingAmount']),
      rating: ClientRating.fromApi(json['rating']),
      statusText: statusText,
      status: DueInstallmentStatus.fromApi(statusText),
    );
  }

  /// نسبة التقدّم من [installmentProgress] ("4/12" → 0.33)، و`null` لو
  /// الصيغة مش مفهومة.
  double? get progress {
    final parts = installmentProgress.split('/');
    if (parts.length != 2) return null;
    final paid = int.tryParse(parts.first.trim());
    final total = int.tryParse(parts.last.trim());
    if (paid == null || total == null || total <= 0) return null;
    return (paid / total).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
        installmentId,
        contractId,
        clientId,
        clientName,
        productName,
        installmentProgress,
        amount,
        dueDate,
        paymentType,
        remainingAmount,
        rating,
        statusText,
        status,
      ];
}
