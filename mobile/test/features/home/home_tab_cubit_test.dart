import 'package:car_damage_app/features/home/presentation/cubit/home_tab_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('commence sur l\'estimation et change d\'onglet', () {
    final cubit = HomeTabCubit();
    expect(cubit.state, HomeTab.home);
    cubit.select(HomeTab.assistant);
    expect(cubit.state, HomeTab.assistant);
    cubit.close();
  });
}
