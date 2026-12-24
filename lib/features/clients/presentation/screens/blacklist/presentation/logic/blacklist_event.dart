import 'package:equatable/equatable.dart';

sealed class BlacklistEvent extends Equatable {
  const BlacklistEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة.
class LoadBlacklistEvent extends BlacklistEvent {
  /// `false` في السحب للتحديث عشان البيانات القديمة تفضل ظاهرة.
  final bool reset;

  const LoadBlacklistEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

/// بتحمّل الصفحة اللي بعدها.
class LoadMoreBlacklistEvent extends BlacklistEvent {
  const LoadMoreBlacklistEvent();
}

/// بتغيّر نص البحث (debounce 400ms في الـ bloc).
class SearchBlacklistEvent extends BlacklistEvent {
  final String search;

  const SearchBlacklistEvent(this.search);

  @override
  List<Object?> get props => [search];
}
