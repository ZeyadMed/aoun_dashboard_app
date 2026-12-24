import 'dart:io';

import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/helpers/image_compress_function.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import '../../../../models/client_details_model.dart';
import 'client_form_model_request.dart';

abstract interface class ClientFormDataSource {
  /// `POST /clients` — بيرجع `CreatedClientDto`.
  ///
  /// لو المندوب هو اللي ضاف العميل، السيرفر بيربطه بيه تلقائياً.
  Future<Either<Failure, ClientDetails>> createClient(
    ClientFormRequest request,
  );

  /// `PUT /clients/{id}` — نفس الحقول من غير كلمة المرور.
  Future<Either<Failure, ClientDetails>> updateClient(
    int id,
    ClientFormRequest request,
  );
}

class ClientFormDataSourceImpl implements ClientFormDataSource {
  final GenericDataSource genericDataSource;
  final ImageCompressHelper _compressor;

  ClientFormDataSourceImpl(
    this.genericDataSource, {
    ImageCompressHelper? compressor,
  }) : _compressor = compressor ?? ImageCompressHelper();

  /// جودة ضغط الصورة قبل الرفع.
  static const int _imageQuality = 70;

  @override
  Future<Either<Failure, ClientDetails>> createClient(
    ClientFormRequest request,
  ) =>
      _send(
        endpoint: Endpoints.clients,
        method: 'POST',
        request: request,
        includePassword: true,
      );

  @override
  Future<Either<Failure, ClientDetails>> updateClient(
    int id,
    ClientFormRequest request,
  ) =>
      _send(
        endpoint: Endpoints.clientDetails(id),
        method: 'PUT',
        request: request,
        includePassword: false,
      );

  Future<Either<Failure, ClientDetails>> _send({
    required String endpoint,
    required String method,
    required ClientFormRequest request,
    required bool includePassword,
  }) async {
    // الضغط مرة واحدة هنا؛ الـ MultipartFile نفسه بيتبني من جديد في كل
    // محاولة جوه `sendMultipart`.
    final File? image = request.image == null
        ? null
        : await _compressor.compressFile(request.image!, quality: _imageQuality);

    final result = await genericDataSource.sendMultipart<ClientDetails>(
      endpoint: endpoint,
      method: method,
      fields: request.toFields(includePassword: includePassword),
      files: {'image': ?image},
      fromJson: (json) => ClientDetails.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
    );

    return result.fold((fail) => Left(fail), (client) => Right(client));
  }
}
