import 'package:equatable/equatable.dart';

import '../../data/client_orders_model_request.dart';

/// أكشنز طلب العميل.
enum ClientOrderAction { reject, convert }

sealed class ClientOrderActionsEvent extends Equatable {
  final int orderId;

  const ClientOrderActionsEvent(this.orderId);

  ClientOrderAction get action;

  @override
  List<Object?> get props => [orderId];
}

class RejectClientOrderEvent extends ClientOrderActionsEvent {
  const RejectClientOrderEvent(super.orderId);

  @override
  ClientOrderAction get action => ClientOrderAction.reject;
}

class ConvertClientOrderEvent extends ClientOrderActionsEvent {
  final ConvertOrderRequest request;

  const ConvertClientOrderEvent(super.orderId, this.request);

  @override
  ClientOrderAction get action => ClientOrderAction.convert;

  @override
  List<Object?> get props => [orderId, request];
}
