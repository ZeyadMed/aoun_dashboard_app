import 'package:equatable/equatable.dart';

sealed class HomeSectionEvent extends Equatable {
  const HomeSectionEvent();

  @override
  List<Object?> get props => [];
}

/// بيحمّل بيانات القسم.
class LoadHomeSectionEvent extends HomeSectionEvent {
  /// `true`: بيفضّي البيانات ويعرض shimmer (أول فتح أو إعادة المحاولة).
  /// `false`: بيسيب البيانات الحالية ظاهرة لحد ما الجديدة توصل (السحب
  /// للتحديث، أو تغيير حصل في شاشة تانية).
  final bool reset;

  const LoadHomeSectionEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}
