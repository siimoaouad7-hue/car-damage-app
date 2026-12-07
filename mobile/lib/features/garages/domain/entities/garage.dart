import 'package:equatable/equatable.dart';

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
  });

  final String id;
  final String name;
  final String district;
  final double distanceKm;
  final double rating; // sur 5
  final bool isOpen;
  final String phone; // format international, ex. +212500000001
  final String address;

  @override
  List<Object?> get props => [id];
}
