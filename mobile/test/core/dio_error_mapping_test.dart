import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/core/network/dio_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _bad(int code) {
  final req = RequestOptions(path: '/x');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: req, statusCode: code),
  );
}

void main() {
  test('pas de serveur → NetworkFailure', () {
    final e = DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError);
    expect(mapDioException(e), isA<NetworkFailure>());
  });

  test('erreur web sans réponse (CORS / serveur arrêté) → NetworkFailure', () {
    final e = DioException(requestOptions: RequestOptions(path: '/x'));
    expect(mapDioException(e), isA<NetworkFailure>());
  });

  test('codes HTTP → Failure typées', () {
    expect(mapDioException(_bad(401)), isA<SessionExpiredFailure>());
    expect(mapDioException(_bad(404)), isA<NotFoundFailure>());
    expect(mapDioException(_bad(409)), isA<ConflictFailure>());
    expect(mapDioException(_bad(422)), isA<ValidationFailure>());
    expect(mapDioException(_bad(500)), isA<ServerFailure>());
  });
}
