import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/garage.dart';
import '../../domain/usecases/get_nearby_garages.dart';

/// Liste des garagistes proches (vide tant qu'elle charge).
class GaragesCubit extends Cubit<List<Garage>> {
  GaragesCubit(this._getNearby) : super(const []);

  final GetNearbyGarages _getNearby;

  Future<void> load() async => emit(await _getNearby());
}
