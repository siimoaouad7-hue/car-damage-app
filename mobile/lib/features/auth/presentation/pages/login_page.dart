import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/validation/auth_validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/auth_field_error_text.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_input_formatters.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/form_field_check.dart';
import '../widgets/password_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _emailFocus = FocusNode(), _passFocus = FocusNode();

  // Champs dans l'ordre d'affichage : état « prêt » du bouton et focus
  // sur le premier champ à corriger.
  late final _checks = [
    FormFieldCheck(_emailFocus, () => AuthValidators.email(_emailCtrl.text) == null),
    FormFieldCheck(_passFocus, () => AuthValidators.loginPassword(_passCtrl.text) == null),
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      _checks.focusFirstInvalid();
      return;
    }
    HapticFeedback.lightImpact();
    TextInput.finishAutofillContext();
    context.read<AuthBloc>().add(LoginRequested(
          email: AuthValidators.normalizeEmail(_emailCtrl.text),
          password: _passCtrl.text,
        ));
  }

  /// Le lien est envoyé à l'adresse saisie ; sans adresse valide, on la demande.
  void _forgotPassword() {
    if (AuthValidators.email(_emailCtrl.text) != null) {
      showAppInfo(context, AppLocalizations.of(context)!.loginForgotNeedEmail);
      _emailFocus.requestFocus();
      return;
    }
    context.read<AuthBloc>().add(PasswordResetRequested(AuthValidators.normalizeEmail(_emailCtrl.text)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AuthResultListener(
      child: AuthScaffold(
        eyebrow: l.authEyebrowLogin,
        title: l.loginTitle,
        subtitle: l.loginSubtitle,
        children: [
          AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    controller: _emailCtrl,
                    focusNode: _emailFocus,
                    label: l.fieldEmail,
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email, AutofillHints.username],
                    inputFormatters: AuthInputFormatters.email,
                    validator: localizedValidator(l, AuthValidators.email),
                    onSubmitted: (_) => _passFocus.requestFocus(),
                  ),
                  const SizedBox(height: MsSize.md),
                  PasswordField(
                    controller: _passCtrl,
                    focusNode: _passFocus,
                    label: l.fieldPassword,
                    textInputAction: TextInputAction.done,
                    validator: localizedValidator(l, AuthValidators.loginPassword),
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: _forgotPassword,
              child: Text(l.loginForgotPassword, style: MsText.label(context, color: MsColors.goldDark)),
            ),
          ),
          const SizedBox(height: MsSize.lg),
          ListenableBuilder(
            listenable: Listenable.merge([_emailCtrl, _passCtrl]),
            builder: (_, __) => BlocBuilder<AuthBloc, AuthState>(
              builder: (_, state) => MsButton(
                label: l.loginButton,
                loading: state is AuthLoading,
                ready: _checks.allValid,
                onTap: _submit,
              ),
            ),
          ),
          const SizedBox(height: MsSize.sm),
          const GoogleSignInButton(),
          const SizedBox(height: MsSize.lg),
          AuthFooterLink(
            text: l.loginNoAccount,
            linkText: l.loginSignUp,
            onTap: () => context.go(AppRoutes.register),
          ),
        ],
      ),
    );
  }
}
