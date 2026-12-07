import '../entities/garage.dart';
import '../repositories/garage_repository.dart';

class GetNearbyGarages {
  const GetNearbyGarages(this._repository);
  final GarageRepository _repository;

  Future<List<Garage>> call() => _repository.nearby();
}
