import 'package:equatable/equatable.dart';

sealed class DueInstallmentsEvent extends Equatable {
  const DueInstallmentsEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة.
class LoadDueInstallmentsEvent extends DueInstallmentsEvent {
  /// `true`: بتفضّي الليستة وبتعرض shimmer (أول فتح أو إعادة المحاولة).
  /// `false`: بتسيب البيانات ظاهرة لحد ما الجديدة توصل (السحب للتحديث).
  final bool reset;

  const LoadDueInstallmentsEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

/// بتحمّل الصفحة اللي بعدها عند الوصول لآخر الليستة.
class LoadMoreDueInstallmentsEvent extends DueInstallmentsEvent {
  const LoadMoreDueInstallmentsEvent();
}
