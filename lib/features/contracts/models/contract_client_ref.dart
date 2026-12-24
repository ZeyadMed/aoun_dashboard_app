import 'package:equatable/equatable.dart';

/// العميل المختار في فورم العقد — بيتبعت في `extra` من شاشة العميل
/// عشان الاسم يظهر على طول من غير طلب.
class ContractClientRef extends Equatable {
  final int id;

  /// فاضي لو الفورم اتفتح من لينك فيه رقم العميل بس.
  final String name;
  final String? phone;

  const ContractClientRef({required this.id, this.name = '', this.phone});

  @override
  List<Object?> get props => [id, name, phone];
}
