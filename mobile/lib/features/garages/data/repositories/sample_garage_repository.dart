import '../../domain/entities/garage.dart';
import '../../domain/repositories/garage_repository.dart';

/// shortcut: garagistes FICTIFS (noms, adresses, numéros en 0500… non attribués),
/// à remplacer par une implémentation serveur quand l'API existera.
class SampleGarageRepository implements GarageRepository {
  const SampleGarageRepository();

  static const _garages = [
    Garage(id: 'g1', name: 'Atelier Atlas Carrosserie', district: 'Maârif', distanceKm: 1.2,
        rating: 4.8, isOpen: true, phone: '+212500000001', address: '12 rue des Orangers, Maârif, Casablanca'),
    Garage(id: 'g2', name: 'Garage Al Amal', district: 'Gauthier', distanceKm: 2.4,
        rating: 4.6, isOpen: true, phone: '+212500000002', address: '45 rue des Palmiers, Gauthier, Casablanca'),
    Garage(id: 'g3', name: 'Auto Soin Anfa', district: 'Anfa', distanceKm: 3.1,
        rating: 4.5, isOpen: true, phone: '+212500000003', address: '8 avenue des Jasmins, Anfa, Casablanca'),
    Garage(id: 'g4', name: 'Carrosserie Bab Marrakech', district: 'Médina', distanceKm: 4.7,
        rating: 4.3, isOpen: false, phone: '+212500000004', address: '3 derb des Artisans, Médina, Casablanca'),
  ];

  @override
  Future<List<Garage>> nearby() async => _garages;
}
