import 'package:flutter/material.dart';

import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../data/app_users_data_source.dart';
import '../../../../../models/app_user_model.dart';

/// بيجيب المستخدم (`GET app-users/{id}`) قبل فورم التعديل.
///
/// طلب قراءة واحد من غير حالة تانية، فـ `FutureBuilder` على الـ
/// DataSource أبسط من Bloc كامل.
class AppUserFormLoader extends StatefulWidget {
  const AppUserFormLoader({
    super.key,
    required this.userId,
    required this.builder,
  });

  final String userId;
  final Widget Function(AppUser user) builder;

  @override
  State<AppUserFormLoader> createState() => _AppUserFormLoaderState();
}

class _AppUserFormLoaderState extends State<AppUserFormLoader> {
  late Future<Either<Failure, AppUser>> _future = _load();

  Future<Either<Failure, AppUser>> _load() =>
      getIt<AppUsersDataSource>().getUser(widget.userId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Either<Failure, AppUser>>(
      future: _future,
      builder: (context, snapshot) {
        final result = snapshot.data;
        if (result == null) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        return result.fold(
          (failure) => AppErrorView(
            message: failure.message,
            onRetry: () => setState(() => _future = _load()),
          ),
          widget.builder,
        );
      },
    );
  }
}
