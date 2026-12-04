import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/password_field.dart';
import '../widgets/phone_field.dart';
import '../widgets/register_method_toggle.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _usePhone = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // Provisoire (Phase 2 : OTP SMS Firebase) : le numéro sert d'identifiant.
  String get _identifier => _usePhone
      ? '212${_phoneCtrl.text.trim().replaceAll(' ', '')}@phone.cardamage.ma'
      : _emailCtrl.text;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(RegisterRequested(
          email: _identifier,
          password: _passCtrl.text,
          fullName: _nameCtrl.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AuthResultListener(
      child: AuthScaffold(
        title: l.registerTitle,
        subtitle: l.registerSubtitle,
        children: [
          const SizedBox(height: AppSpacing.xxxl),
          RegisterMethodToggle(
            usePhone: _usePhone,
            labelEmail: l.registerTabEmail,
            labelPhone: l.registerTabPhone,
            onChanged: (v) => setState(() => _usePhone = v),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppField(
                    controller: _nameCtrl,
                    label: l.fieldName,
                    icon: Icons.person_outline_rounded,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l.errorRequired : null,
                  ),
                  const SizedBox(height: AppSpacing.field),
                  AnimatedSwitcher(
                    duration: AppDurations.switchAnim,
                    child: _usePhone
                        ? PhoneField(controller: _phoneCtrl, errorMsg: l.errorPhoneInvalid)
                        : AppField(
                            key: const ValueKey('email'),
                            controller: _emailCtrl,
                            label: l.fieldEmail,
                            icon: Icons.alternate_email_rounded,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => v == null || !v.contains('@')
                                ? l.errorEmailInvalid
                                : null,
                          ),
                  ),
                  const SizedBox(height: AppSpacing.field),
                  PasswordField(
                    controller: _passCtrl,
                    label: l.fieldPassword,
                    validator: (v) =>
                        v == null || v.length < 6 ? l.errorPasswordMin : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l.registerPasswordHint, style: AppTextStyles.hint(context)),
                  const SizedBox(height: AppSpacing.xxl),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (_, state) => AppPrimaryButton(
                      label: l.registerButton,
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
            text: l.registerHasAccount,
            linkText: l.registerLoginLink,
            onTap: () => context.go(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
