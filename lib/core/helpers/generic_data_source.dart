part of "helpers.dart";

class GenericDataSource {
  final ApiConsumer _apiConsumer;

  GenericDataSource(this._apiConsumer);

  Future<Either<Failure, List<T>>> fetchData<T>({
    required String endpoint,
    PaginationParams? paginationParams,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    Map<String, dynamic>? headers,
    required T Function(dynamic) fromJson,
  }) async {
    final result = await _apiConsumer.get(
      endpoint,
      queryParameters: {
        if (paginationParams != null) ...paginationParams.toJson(),
        ...?queryParameters,
      }..removeWhere((key, value) => value == null || value == ''),
      headers: headers,
      data: data,
    );

    return result.fold((left) => Left(left), (right) {
      try {
        final responseData = right['data'];

        // ✅ Case 1: data مباشرة List
        if (responseData is List) {
          return Right(responseData.map((e) => fromJson(e)).toList());
        }

        // ✅ Case 2: data هو Map وجواه data List (paginated)
        if (responseData is Map) {
          final innerData = responseData['data'];
          if (innerData is List) {
            return Right(innerData.map((e) => fromJson(e)).toList());
          }
        }

        // ✅ Case 3: `{ items: [] }` في الـ root أو جوه data
        final items = right['items'] ??
            (responseData is Map ? responseData['items'] : null);
        if (items is List) {
          return Right(items.map((e) => fromJson(e)).toList());
        }

        return const Right([]);
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return const Right([]);
      }
    });
  }

  Future<Either<Failure, T>> fetchResult<T>({
    required String endpoint,
    PaginationParams? params,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    final result = await _apiConsumer.get(
      endpoint,
      data: data,
      queryParameters: {
        if (params != null) ...params.toJson(),
        ...?queryParameters,
      },
      headers: headers,
    );
    return result.fold((left) => Left(left), (right) {
      try {
        if (T == Null) {
          return Right(null as T);
        }

        final apiData = right["data"];
        final message = right["message"];
        if (T == String) {
          logger('apiData: $apiData');
          return Right((right["result"] ?? apiData ?? "") as T);
        }
        if (fromJson != null) {
          Map<String, dynamic> dataToInject;
          if (apiData is Map<String, dynamic>) {
            dataToInject = Map<String, dynamic>.from(apiData);
          } else {
            dataToInject = {};
          }

          if (message != null) {
            dataToInject['message'] = message;
          }
          return Right(fromJson(dataToInject));
        }
        return Right(null as T);
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  Future<Either<Failure, T>> postData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
    bool skipAuthRefresh = false, // Add this parameter
  }) async {
    final result = await _apiConsumer.post(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      headers: {...headers ?? {}},
      skipAuthRefresh: skipAuthRefresh, // Pass it through
    );
    return result.fold((left) => Left(left), (right) {
      try {
        final apiData = right['data'];
        final message = right['message'];

        if (T == int) {
          if (apiData is Map) {
            return Right((apiData['driverId'] ?? 0) as T);
          }
          return Right((apiData ?? 0) as T);
        }
        if (T == Null) {
          return Right(null as T);
        } else if (T == String) {
          logger('right: $right');
          return Right((apiData ?? "") as T);
        } else {
          if (fromJson != null) {
            Map<String, dynamic> dataToInject;

            // لو apiData مش Map أو فاضية، جرّب الـ response كله.
            if (apiData is! Map<String, dynamic> || apiData.isEmpty) {
              // الـ response كله لو مبيّن إنه شايل البيانات الفعلية (توكن مثلاً)
              if (right.containsKey('accessToken') ||
                  right.containsKey('refreshToken')) {
                dataToInject = Map<String, dynamic>.from(right);
              } else {
                dataToInject = {};
              }
            } else {
              dataToInject = Map<String, dynamic>.from(apiData);
            }

            if (message != null) {
              dataToInject['message'] = message;
            }
            return Right(fromJson(dataToInject));
          }
          return Right(null as T);
        }
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  Future<Either<Failure, T>> postFormData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    // Process the data to handle lists properly
    final processedData = _processFormData(data ?? {});

    final result = await _apiConsumer.uploadFile(
      endpoint,
      formData: await processedData,
      queryParameters: queryParameters,
      options: Options(headers: headers),
    );

    return result.fold((left) => Left(left), (right) {
      try {
        if (T == Null) {
          return Right(null as T);
        } else if (T == int) {
          return Right((right['result'] ?? 0) as T);
        } else if (T == String) {
          logger('right: $right');
          return Right((right['redirect_url'] ?? "") as T);
        } else {
          return Right(null as T);
        }
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  /// بيبعت multipart/form-data (POST أو PUT) وبيحلل `data` في الرد بـ [fromJson].
  ///
  /// - [fields]: القيم النصية، والقيم الـ `null` بتتشال قبل الإرسال.
  /// - [files]: الملفات، وبتتحوّل لـ [MultipartFile] **جديد في كل محاولة**،
  ///   عشان الطلب يفضل شغّال لو اتعاد بعد تجديد التوكن.
  /// - [onSendProgress]: نسبة الرفع (`sent` / `total`).
  Future<Either<Failure, T>> sendMultipart<T>({
    required String endpoint,
    String method = 'POST',
    required Map<String, dynamic> fields,
    Map<String, File>? files,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic json)? fromJson,
    ProgressCallback? onSendProgress,
  }) async {
    final cleanFields = Map<String, dynamic>.from(fields)
      ..removeWhere((key, value) => value == null);

    final result = await _apiConsumer.sendMultipart(
      endpoint,
      method: method,
      queryParameters: queryParameters,
      headers: headers,
      onSendProgress: onSendProgress,
      buildFormData: () async => FormData.fromMap({
        ...cleanFields,
        if (files != null)
          for (final entry in files.entries)
            entry.key: await MultipartFile.fromFile(
              entry.value.path,
              filename: entry.value.uri.pathSegments.last,
              contentType: _mediaTypeFor(entry.value.path),
            ),
      }),
    );

    return result.fold((left) => Left(left), (right) {
      try {
        if (T == Null) return Right(null as T);

        final apiData = right['data'];
        if (fromJson != null) return Right(fromJson(apiData ?? right));
        return Right(null as T);
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  /// نوع الملف من الامتداد. من غيره Dio بيبعت `application/octet-stream`،
  /// وفيه سيرفرات بترفض الصور بالنوع ده.
  DioMediaType? _mediaTypeFor(String path) {
    final ext = path.split('.').last.toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => DioMediaType('image', 'jpeg'),
      'png' => DioMediaType('image', 'png'),
      'webp' => DioMediaType('image', 'webp'),
      'heic' => DioMediaType('image', 'heic'),
      _ => null,
    };
  }

  Future<Map<String, dynamic>> _processFormData(
    Map<String, dynamic> data,
  ) async {
    final processed = <String, dynamic>{};

    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is File) {
        // Handle File objects by converting to MultipartFile
        final file = value;
        final fileName = file.path.split('/').last;
        processed[key] = await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        );
      } else if (value is List) {
        // Handle lists
        processed.remove(key);
        for (int i = 0; i < value.length; i++) {
          if (value[i] is File) {
            // Handle File in list
            final file = value[i] as File;
            final fileName = file.path.split('/').last;
            processed['$key[$i]'] = await MultipartFile.fromFile(
              file.path,
              filename: fileName,
            );
          } else {
            processed['$key[$i]'] = value[i];
          }
        }
      } else if (value is Map) {
        // Recursively process maps
        try {
          final stringMap = Map<String, dynamic>.from(value);
          processed[key] = await _processFormData(stringMap);
        } catch (e) {
          final convertedMap = <String, dynamic>{};
          value.forEach((k, v) => convertedMap[k.toString()] = v);
          processed[key] = await _processFormData(convertedMap);
        }
      } else {
        processed[key] = value;
      }
    }

    return processed;
  }

  Future<Either<Failure, T>> deleteData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final result = await _apiConsumer.delete(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold((left) => Left(left), (right) {
      try {
        if (T == Null) {
          return Right(null as T);
        } else if (T == int) {
          return Right(right['id'] ?? 0 as T);
        } else if (T == String) {
          logger('right: $right');
          return Right(right['redirect_url'] ?? "" as T);
        } else {
          return Right(null as T);
        }
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  Future<Either<Failure, T>> patchData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic json)? fromJson,
  }) async {
    final result = await _apiConsumer.patch(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
    );

    return result.fold((left) => Left(left), (right) {
      try {
        final apiData = right['data'];

        if (T == Null) {
          return Right(null as T);
        } else if (T == int) {
          return Right((apiData?['id'] ?? 0) as T);
        } else if (T == String) {
          return Right((apiData ?? "") as T);
        } else {
          if (fromJson != null) {
            return Right(fromJson(apiData ?? right));
          }
          return Left(ParsingFailure(message: "fromJson is required"));
        }
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  Future<Either<Failure, T>> updateData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic json)? fromJson,
  }) async {
    final result = await _apiConsumer.put(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold((left) => Left(left), (right) {
      try {
        final apiData = right['data'] ?? right;
        if (T == Null) {
          return Right(null as T);
        } else if (T == int) {
          return Right(right['id'] ?? 0 as T);
        } else if (T == String) {
          logger('right: $right');
          return Right(right['redirect_url'] ?? "" as T);
        } else if (fromJson != null) {
          return Right(fromJson(apiData));
        } else {
          return Right(null as T);
        }
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  /// طلب من غير ما يدوّر على `data` في الرد — للـ endpoints اللي مش عليها
  /// الـ wrapper `{statusCode, message, data}` (زي `app-users`).
  ///
  /// [parse] بتاخد الرد زي ما الـ [ApiConsumer] رجّعه: الـ object زي ما هو،
  /// والـ array أو النص ملفوفين في `{'data': ...}`. أخطاء الـ parsing بترجع
  /// [ParsingFailure].
  Future<Either<Failure, T>> sendRaw<T>({
    required HttpMethod method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic> body) parse,
  }) async {
    final result = switch (method) {
      HttpMethod.get => _apiConsumer.get(
          endpoint,
          queryParameters: queryParameters,
          headers: headers,
        ),
      HttpMethod.post => _apiConsumer.post(
          endpoint,
          data: data,
          queryParameters: queryParameters,
          headers: headers,
        ),
      HttpMethod.put => _apiConsumer.put(
          endpoint,
          data: data,
          queryParameters: queryParameters,
          headers: headers,
        ),
      HttpMethod.delete => _apiConsumer.delete(
          endpoint,
          data: data,
          queryParameters: queryParameters,
          headers: headers,
        ),
    };

    return (await result).fold((left) => Left(left), (right) {
      try {
        return Right(parse(right));
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }

  // ─── Backward-compat aliases used by feature data sources ───
  Future<Either<Failure, List<T>>> fetchList<T>({
    required String endpoint,
    PaginationParams? paginationParams,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? data,
    Map<String, dynamic>? headers,
    required T Function(dynamic) fromJson,
  }) => fetchData<T>(
    endpoint: endpoint,
    paginationParams: paginationParams,
    queryParameters: {
      ...?queryParameters,
      ...?queryParams,
    },
    data: data,
    headers: headers,
    fromJson: fromJson,
  );

  Future<Either<Failure, T>> fetchSingle<T>({
    required String endpoint,
    PaginationParams? params,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? data,
    Map<String, dynamic>? headers,
    T Function(dynamic)? fromJson,
  }) => fetchResult<T>(
    endpoint: endpoint,
    params: params,
    queryParameters: {
      ...?queryParameters,
      ...?queryParams,
    },
    data: data,
    headers: headers,
    fromJson: fromJson,
  );

  Future<Either<Failure, T>> head<T>({
    required String endpoint,
    required int id,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    final result = await _apiConsumer.head(
      endpoint,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold((left) => Left(left), (right) {
      try {
        if (T == Null) {
          return Right(null as T);
        } else if (T == String) {
          logger('right: $right');
          return Right(right['redirect_url'] ?? "" as T);
        } else {
          return Right(null as T);
        }
      } catch (e, stackTrace) {
        loggerError(stackTrace);
        loggerWarn(e.toString());
        return Left(ParsingFailure(message: e.toString()));
      }
    });
  }
}

/// نوع الطلب في [GenericDataSource.sendRaw].
enum HttpMethod { get, post, put, delete }
