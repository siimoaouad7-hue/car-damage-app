import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/core/network/dio_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _bad(int code, [Object? data]) {
  final req = RequestOptions(path: '/x');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: req, statusCode: code, data: data),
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
    expect(mapDioException(_bad(429)), isA<LimitReachedFailure>());
    expect(mapDioException(_bad(500)), isA<ServerFailure>());
  });

  test('422 : codes par champ lus dans la réponse du serveur', () {
    final f = mapDioException(_bad(422, {
      'detail': 'Données invalides',
      'errors': [
        {'field': 'email', 'code': 'email_invalid'},
        {'field': 'password', 'code': 'password_too_short'},
      ],
    }));
    expect((f as ValidationFailure).codes, ['email_invalid', 'password_too_short']);
    expect((mapDioException(_bad(422, 'texte')) as ValidationFailure).codes, isEmpty);
  });
}
