import 'package:aoun_dashboard_app/core/service_locator/init/init.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../logic/login_bloc.dart';
import '../widget/login_form.dart';
import '../widget/login_header.dart';
import '../widget/login_listener.dart';

/// تسجيل الدخول للوحة التحكم بالإيميل وكلمة المرور.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (_) => getIt<LoginBloc>(),
      child: const LoginListener(
        child: Scaffold(
          body: Column(
            children: [
              LoginHeader(),
              Expanded(child: LoginForm()),
            ],
          ),
        ),
      ),
    );
  }
}
