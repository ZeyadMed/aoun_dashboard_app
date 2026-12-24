import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import 'json_num.dart';

/// حالة العميل في "أفضل العملاء" — السيرفر بيرجعها نص عربي جاهز.
enum TopClientStatus {
  regular,
  good,
  late,
  unknown;

  /// النصوص هنا قيم الـ API زي ما بترجع بالظبط، مش نصوص UI.
  static TopClientStatus fromApi(String? text) => switch (text?.trim()) {
        'منتظم' => regular,
        'جيد' => good,
        'متأخر' => late,
        _ => unknown,
      };
}

/// عنصر في `GET /api/dashboard/clients/top-this-month` (بحد أقصى 5).
class TopClient extends Equatable {
  final int clientId;
  final String clientName;
  final ClientRating rating;

  /// نص الحالة زي ما السيرفر بعته — بيتعرض كما هو.
  final String statusText;
  final TopClientStatus status;

  /// إجمالي قيمة العقود اللي العميل عملها الشهر ده (المقدم + الأقساط).
  final double amount;

  const TopClient({
    required this.clientId,
    required this.clientName,
    this.rating = ClientRating.none,
    this.statusText = '',
    this.status = TopClientStatus.unknown,
    this.amount = 0,
  });

  factory TopClient.fromJson(Map<String, dynamic> json) {
    final statusText = json['statusText']?.toString() ?? '';
    return TopClient(
      clientId: JsonNum.toInt(json['clientId']),
      clientName: json['clientName']?.toString() ?? '',
      rating: ClientRating.fromApi(json['rating']),
      statusText: statusText,
      status: TopClientStatus.fromApi(statusText),
      amount: JsonNum.toDouble(json['amount']),
    );
  }

  @override
  List<Object?> get props =>
      [clientId, clientName, rating, statusText, status, amount];
}
