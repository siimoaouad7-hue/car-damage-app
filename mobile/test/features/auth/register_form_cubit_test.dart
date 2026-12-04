import 'package:car_damage_app/features/auth/domain/validation/password_strength.dart';
import 'package:car_damage_app/features/auth/presentation/cubit/register_form_cubit.dart';
import 'package:car_damage_app/features/auth/presentation/cubit/register_form_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le formulaire suit méthode, robustesse et CGU', () {
    final cubit = RegisterFormCubit(const PasswordStrengthEvaluator());
    expect(cubit.state, const RegisterFormState());

    cubit.selectMethod(RegisterMethod.phone);
    expect(cubit.state.method, RegisterMethod.phone);

    cubit.passwordChanged('Abcdefgh12!\$');
    expect(cubit.state.strength, PasswordStrength.strong);
    cubit.passwordChanged('');
    expect(cubit.state.strength, PasswordStrength.none);

    cubit.setTermsAccepted(true);
    expect(cubit.state.termsAccepted, isTrue);
    expect(cubit.state.method, RegisterMethod.phone); // le reste est conservé
    cubit.close();
  });
}
