import 'package:dio/dio.dart';
import '../error/failures.dart';
import '../storage/token_storage.dart';
import 'api_client.dart';

/// Implémentation Dio de [ApiClient] : ajoute le jeton et convertit les
/// erreurs Dio en [Failure] typées.
class DioApiClient implements ApiClient {
  DioApiClient({required Dio dio, required TokenStorage tokenStorage})
      : _dio = dio {
    _dio.interceptors.add(_AuthInterceptor(tokenStorage));
  }

  final Dio _dio;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _guard(() => _dio.get(path, queryParameters: query));

  @override
  Future<dynamic> post(String path, {Object? data}) =>
      _guard(() => _dio.post(path, data: data));

  @override
  Future<dynamic> upload(
    String path, {
    required List<int> bytes,
    required String filename,
    String field = 'file',
  }) =>
      _guard(() => _dio.post(
            path,
            data: FormData.fromMap({
              field: MultipartFile.fromBytes(bytes, filename: filename),
            }),
          ));

  Future<dynamic> _guard(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}

/// Traduit une erreur Dio en [Failure] (fonction pure, testable).
Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badResponse:
      return switch (e.response?.statusCode ?? 0) {
        401 || 403 => const SessionExpiredFailure(),
        404 => const NotFoundFailure(),
        409 => const ConflictFailure(),
        400 || 422 => const ValidationFailure(),
        >= 500 => const ServerFailure(),
        _ => const UnknownFailure(),
      };
    default:
      // Sur le web, un serveur arrêté remonte en « unknown » sans réponse.
      return e.response == null ? const NetworkFailure() : const UnknownFailure();
  }
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._tokens);

  final TokenStorage _tokens;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokens.readToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }
}
