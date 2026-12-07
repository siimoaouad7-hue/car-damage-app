import 'package:equatable/equatable.dart';

/// Métier principal d'un garagiste (traduit à l'écran).
enum GarageSpecialty { bodywork, mechanics, paint }

/// Un garagiste proche de l'utilisateur.
class Garage extends Equatable {
  const Garage({
    required this.id,
    required this.name,
    required this.district,
    required this.distanceKm,
    required this.rating,
    required this.isOpen,
    required this.phone,
    required this.address,
    required this.specialty,
    required this.opensAt,
    required this.closesAt,
  });

  final String id;
  final String name;
  final String district;
  final double distanceKm;
  final double rating; // sur 5
  final bool isOpen;
  final String phone; // format international, ex. +212500000001
  final String address;
  final GarageSpecialty specialty;
  final String opensAt; // « 08:30 », du lundi au samedi
  final String closesAt; // « 19:00 »

  @override
  List<Object?> get props => [id];
}
