import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:aoun_dashboard_app/main.dart';
import 'package:go_router/go_router.dart';
import '../enum/snack_bar_enum.dart';
import '../extensions/extensions.dart';
import '../router/app_router.dart';
import '../helpers/helpers.dart';
import '../session/session_manager.dart';
import 'either.dart';
import 'failure.dart';
import 'package:dio/dio.dart';

part 'api_consumer.dart';
part 'base_api_consumer.dart';
part 'endpoints.dart';
part 'auth_interceptor.dart';
