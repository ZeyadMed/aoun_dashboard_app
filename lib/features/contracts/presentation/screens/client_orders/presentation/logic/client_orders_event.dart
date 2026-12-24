import 'package:equatable/equatable.dart';

import '../../../../../../../core/enum/app_enums.dart';

sealed class ClientOrdersEvent extends Equatable {
  const ClientOrdersEvent();

  @override
  List<Object?> get props => [];
}

/// أول صفحة.
class LoadClientOrdersEvent extends ClientOrdersEvent {
  /// `false` في السحب للتحديث: البيانات الحالية تفضل ظاهرة.
  final bool reset;

  const LoadClientOrdersEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

/// الصفحة اللي بعدها.
class LoadMoreClientOrdersEvent extends ClientOrdersEvent {
  const LoadMoreClientOrdersEvent();
}

/// بحث بالاسم أو التليفون — بالـ debounce في الـ bloc.
class SearchClientOrdersEvent extends ClientOrdersEvent {
  final String search;

  const SearchClientOrdersEvent(this.search);

  @override
  List<Object?> get props => [search];
}

/// حالة طلب اتغيّرت بعد الرفض أو التحويل — تحديث محلي من غير طلب.
class ClientOrderStatusChangedEvent extends ClientOrdersEvent {
  final int id;
  final ClientOrderStatus status;

  const ClientOrderStatusChangedEvent(this.id, this.status);

  @override
  List<Object?> get props => [id, status];
}
