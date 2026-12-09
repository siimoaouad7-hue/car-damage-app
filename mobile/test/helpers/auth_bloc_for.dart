import 'package:car_damage_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:car_damage_app/features/auth/domain/usecases/delete_account.dart';
import 'package:car_damage_app/features/auth/domain/usecases/email_verification.dart';
import 'package:car_damage_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/login_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/logout_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/register_user.dart';
import 'package:car_damage_app/features/auth/domain/usecases/send_password_reset.dart';
import 'package:car_damage_app/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:car_damage_app/features/auth/presentation/bloc/auth_bloc.dart';

/// AuthBloc branché sur un seul repository (faux) pour les tests.
AuthBloc authBlocFor(AuthRepository r) => AuthBloc(
      loginUser: LoginUser(r),
      registerUser: RegisterUser(r),
      logoutUser: LogoutUser(r),
      getCurrentUser: GetCurrentUser(r),
      signInWithGoogle: SignInWithGoogle(r),
      sendPasswordReset: SendPasswordReset(r),
      emailVerification: EmailVerification(r),
      deleteAccount: DeleteAccount(r),
    );
