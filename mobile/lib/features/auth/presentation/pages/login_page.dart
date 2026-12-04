import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/validation/auth_validators.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/auth_field_error_text.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';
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
  final _passFocus = FocusNode();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.lightImpact();
    TextInput.finishAutofillContext();
    context.read<AuthBloc>().add(
          LoginRequested(email: _emailCtrl.text.trim(), password: _passCtrl.text),
        );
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
                    label: l.fieldEmail,
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email, AutofillHints.username],
                    validator: localizedValidator(l, AuthValidators.email),
                    onSubmitted: (_) => _passFocus.requestFocus(),
                  ),
                  const SizedBox(height: AppAuthLayout.fieldGap),
                  PasswordField(
                    controller: _passCtrl,
                    focusNode: _passFocus,
                    label: l.fieldPassword,
                    textInputAction: TextInputAction.done,
                    validator: localizedValidator(l, AuthValidators.password),
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => showAppInfo(context, l.loginForgotSoon),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppAuthLayout.minTapTarget),
              ),
              child: Text(l.loginForgotPassword, style: AppTextStyles.captionLink(context)),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (_, state) => AppPrimaryButton(
              label: l.loginButton,
              loading: state is AuthLoading,
              onTap: _submit,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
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
