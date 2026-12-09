import 'package:car_damage_app/core/error/failures.dart';
import 'package:car_damage_app/features/estimation/data/datasources/estimation_remote_data_source.dart';
import 'package:car_damage_app/features/estimation/data/repositories/estimation_repository_impl.dart';
import 'package:car_damage_app/features/estimation/domain/entities/estimation.dart';
import 'package:flutter_test/flutter_test.dart';

class _Remote implements EstimationRemoteDataSource {
  _Remote(this.failure);
  final Failure failure;
  @override
  Future<List<Estimation>> myEstimations() async => throw failure;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('première connexion : compte pas encore créé → historique vide, pas une erreur', () async {
    expect(await EstimationRepositoryImpl(_Remote(const NotFoundFailure())).myEstimations(), isEmpty);
  });

  test('autre échec : remonté tel quel', () {
    expect(EstimationRepositoryImpl(_Remote(const NetworkFailure())).myEstimations(),
        throwsA(isA<NetworkFailure>()));
  });
}
