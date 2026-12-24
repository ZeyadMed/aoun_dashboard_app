import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';

/// الأساس لأكشنز الموديول (حفظ، حذف، تسوية...).
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص ([A]).
/// - `metadata['result']`: رد السيرفر بعد النجاح.
///
/// كل أكشن `droppable`: الضغطة التانية أثناء الحفظ بتتجاهل — من غيرها
/// العملية كانت ممكن تتسجّل مرتين.
abstract class ModuleActionsBloc<E, A> extends Bloc<E, BaseState<A>> {
  ModuleActionsBloc() : super(BaseState<A>());

  bool get isBusy => state.status == Status.loading;

  /// نتيجة آخر أكشن ناجح.
  Object? get result => state.metadata['result'];

  void onAction<T extends E>({
    required A Function(T event) action,
    required Future<Either<Failure, Object?>> Function(T event) request,
    void Function(T event, Object? result)? onSuccess,
  }) {
    on<T>((event, emit) async {
      emit(
        state.copyWith(
          status: Status.loading,
          data: action(event),
          metadata: const {},
        ),
      );

      final response = await request(event);

      response.fold(
        (failure) => emit(
          state.copyWith(
            status: Status.failure,
            failure: failure,
            errorMessage: failure.message,
          ),
        ),
        (value) {
          onSuccess?.call(event, value);
          emit(
            state.copyWith(status: Status.success, metadata: {'result': value}),
          );
        },
      );
    }, transformer: droppable());
  }
}
