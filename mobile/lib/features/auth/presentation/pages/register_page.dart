import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/validation/auth_validators.dart';
import '../../domain/validation/moroccan_phone.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../cubit/register_form_cubit.dart';
import '../cubit/register_form_state.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/auth_field_error_text.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/method_segmented_control.dart';
import '../widgets/password_field.dart';
import '../widgets/password_strength_meter.dart';
import '../widgets/phone_field.dart';
import '../widgets/terms_checkbox.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<RegisterFormCubit>(),
        child: const _RegisterView(),
      );
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();
  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  // Un contrôleur et un focus par champ : pendant la transition email ↔
  // téléphone les deux champs coexistent, ils ne doivent rien partager.
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _emailFocus = FocusNode(), _phoneFocus = FocusNode();
  final _passFocus = FocusNode(), _confirmFocus = FocusNode();

  @override
  void dispose() {
    for (final c in [_nameCtrl, _emailCtrl, _phoneCtrl, _passCtrl, _confirmCtrl]) {
      c.dispose();
    }
    for (final f in [_emailFocus, _phoneFocus, _passFocus, _confirmFocus]) {
      f.dispose();
    }
    super.dispose();
  }

  // Provisoire (Phase 2 : OTP SMS Firebase) : le numéro sert d'identifiant.
  String _identifier(RegisterMethod method) => method == RegisterMethod.phone
      ? '212${MoroccanPhone.normalize(_phoneCtrl.text)}@phone.cardamage.ma'
      : _emailCtrl.text.trim();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.lightImpact();
    TextInput.finishAutofillContext();
    context.read<AuthBloc>().add(RegisterRequested(
          email: _identifier(context.read<RegisterFormCubit>().state.method),
          password: _passCtrl.text,
          fullName: _nameCtrl.text.trim(),
        ));
  }

  void _changeMethod(RegisterMethod method) =>
      context.read<RegisterFormCubit>().selectMethod(method);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final form = context.watch<RegisterFormCubit>();
    final s = form.state;
    return AuthResultListener(
      child: AuthScaffold(
        eyebrow: l.authEyebrowRegister,
        title: l.registerTitle,
        subtitle: l.registerSubtitle,
        plateauSize: AppAuthLayout.plateauSizeCompact,
        children: [
          MethodSegmentedControl(
            value: s.method,
            labelEmail: l.registerTabEmail,
            labelPhone: l.registerTabPhone,
            onChanged: _changeMethod,
          ),
          const SizedBox(height: AppSpacing.lg),
          AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    controller: _nameCtrl,
                    label: l.fieldName,
                    icon: Icons.person_outline_rounded,
                    keyboardType: TextInputType.name,
                    autofillHints: const [AutofillHints.name],
                    validator: localizedValidator(l, AuthValidators.name),
                    onSubmitted: (_) => (s.method == RegisterMethod.phone ? _phoneFocus : _emailFocus)
                        .requestFocus(),
                  ),
                  const SizedBox(height: AppAuthLayout.fieldGap),
                  AnimatedSwitcher(
                    duration: AppDurations.switchAnim,
                    child: s.method == RegisterMethod.phone
                        ? PhoneField(
                            key: const ValueKey(RegisterMethod.phone),
                            controller: _phoneCtrl,
                            focusNode: _phoneFocus,
                            label: l.fieldPhone,
                            validator: localizedValidator(l, AuthValidators.phone),
                            onSubmitted: (_) => _passFocus.requestFocus(),
                          )
                        : AuthTextField(
                            key: const ValueKey(RegisterMethod.email),
                            controller: _emailCtrl,
                            focusNode: _emailFocus,
                            label: l.fieldEmail,
                            icon: Icons.alternate_email_rounded,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            validator: localizedValidator(l, AuthValidators.email),
                            onSubmitted: (_) => _passFocus.requestFocus(),
                          ),
                  ),
                  const SizedBox(height: AppAuthLayout.fieldGap),
                  PasswordField(
                    controller: _passCtrl,
                    focusNode: _passFocus,
                    label: l.fieldPassword,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: localizedValidator(l, AuthValidators.password),
                    onChanged: form.passwordChanged,
                    onSubmitted: (_) => _confirmFocus.requestFocus(),
                  ),
                  PasswordStrengthMeter(strength: s.strength),
                  const SizedBox(height: AppAuthLayout.fieldGap),
                  PasswordField(
                    controller: _confirmCtrl,
                    focusNode: _confirmFocus,
                    label: l.fieldConfirmPassword,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.done,
                    validator: localizedValidator(
                        l, (v) => AuthValidators.confirmPassword(v, _passCtrl.text)),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TermsCheckbox(
                    value: s.termsAccepted,
                    onChanged: form.setTermsAccepted,
                    prefix: l.registerTermsPrefix,
                    link: l.registerTermsLink,
                    validate: (v) => AuthValidators.terms(v)?.message(l),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (_, state) => AppPrimaryButton(
              label: l.registerButton,
              loading: state is AuthLoading,
              onTap: _submit,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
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
