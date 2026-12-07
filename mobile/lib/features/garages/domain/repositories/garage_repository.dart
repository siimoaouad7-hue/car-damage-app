import '../entities/garage.dart';

/// Source des garagistes. Aujourd'hui des exemples fictifs ; demain le
/// serveur, sans toucher aux écrans ni au use case.
abstract interface class GarageRepository {
  /// Garagistes du plus proche au plus loin.
  Future<List<Garage>> nearby();
}
