import 'package:aoun_dashboard_app/core/local_storage/local_storage.dart';
import 'package:aoun_dashboard_app/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../extensions/extensions.dart';

import 'package:get_it/get_it.dart';

import '../helpers/helpers.dart';
import '../http/http.dart';
import '../permissions/permissions.dart';
import '../session/session_manager.dart';

part 'shared_service_locator/shared_service_locator.dart';
