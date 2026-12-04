import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';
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

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          LoginRequested(email: _emailCtrl.text, password: _passCtrl.text),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AuthResultListener(
      child: AuthScaffold(
        title: l.loginTitle,
        subtitle: l.loginSubtitle,
        children: [
          const SizedBox(height: AppSpacing.h40),
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppField(
                    controller: _emailCtrl,
                    label: l.fieldEmail,
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) =>
                        v == null || !v.contains('@') ? l.errorEmailInvalid : null,
                  ),
                  const SizedBox(height: AppSpacing.field),
                  PasswordField(
                    controller: _passCtrl,
                    label: l.fieldPassword,
                    validator: (v) =>
                        v == null || v.length < 6 ? l.errorPasswordMin : null,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (_, state) => AppPrimaryButton(
                      label: l.loginButton,
                      loading: state is AuthLoading,
                      onTap: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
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
