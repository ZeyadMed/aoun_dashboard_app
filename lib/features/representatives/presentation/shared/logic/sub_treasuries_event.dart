import 'package:equatable/equatable.dart';

/// بتحمّل خزن المناديب وعمولاتهم.
class LoadSubTreasuriesEvent extends Equatable {
  /// `false`: البيانات الحالية بتفضل ظاهرة لحد ما الجديدة توصل.
  final bool reset;

  const LoadSubTreasuriesEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}
