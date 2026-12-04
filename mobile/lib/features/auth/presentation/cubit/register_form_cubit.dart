import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/validation/password_strength.dart';
import 'register_form_state.dart';

/// Pilote l'interface du formulaire d'inscription : méthode choisie,
/// robustesse du mot de passe, acceptation des CGU.
/// L'évaluateur est injecté (get_it) : on peut changer la règle sans
/// toucher à l'écran.
class RegisterFormCubit extends Cubit<RegisterFormState> {
  RegisterFormCubit(this._evaluator) : super(const RegisterFormState());

  final PasswordStrengthEvaluator _evaluator;

  void selectMethod(RegisterMethod method) => emit(state.copyWith(method: method));

  void passwordChanged(String password) =>
      emit(state.copyWith(strength: _evaluator.evaluate(password)));

  void setTermsAccepted(bool accepted) =>
      emit(state.copyWith(termsAccepted: accepted));
}
