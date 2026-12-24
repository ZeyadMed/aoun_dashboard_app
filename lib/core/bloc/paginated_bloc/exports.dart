import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import '../../enum/status.dart';
import '../../helpers/helpers.dart';
import '../../http/either.dart';
import '../../http/failure.dart';
import '../../local_storage/local_storage.dart';
import '../../service_locator/init/init.dart';
part 'paginated_event.dart';
part '../base_state/base_state.dart';
part 'paginated_bloc.dart';
part '../enum_bloc/enum_bloc.dart';
part '../enum_bloc/enum_event.dart';
part '../enum_bloc/enum_state.dart';
part '../../extensions/base_state_extension.dart';
part '../event_transformers/event_transformers.dart';

// Backward-compatibility alias: feature screens reference PaginatedState<T>.
typedef PaginatedState<T> = BaseState<T>;
