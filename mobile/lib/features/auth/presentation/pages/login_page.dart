import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_text_styles.dart';
import '../../../../core/design_system/widgets/app_field.dart';
import '../../../../core/design_system/widgets/app_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  late final AnimationController _bgCtrl;
  late final AnimationController _entryCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: AppDurations.bgLoop)..repeat();
    _entryCtrl = AnimationController(vsync: this, duration: AppDurations.entry);
    _fade  = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    Future.microtask(() => _entryCtrl.forward());
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _entryCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final c = AppColorScheme.of(context);
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
                painter: AuthBgPainter(_bgCtrl.value, c), size: size),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.xxxl),
                child: FadeTransition(
                  opacity: _fade,
                  child: SlideTransition(
                    position: _slide,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: BlocConsumer<AuthBloc, AuthState>(
                        listener: (ctx, state) {
                          if (state is AuthSuccess) ctx.go('/home');
                          if (state is AuthFailure) {
                            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                              content: Text(state.message),
                              backgroundColor: AppColorScheme.errorText,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.md)),
                            ));
                          }
                        },
                        builder: (ctx, state) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              AuthBackBtn(onTap: () => ctx.go('/splash')),
                              const Spacer(),
                              Text(l.appBrand,
                                  style: AppTextStyles.logo.copyWith(color: c.muted)),
                            ]),
                            const SizedBox(height: 48),
                            Text(l.loginTitle, style: AppTextStyles.pageTitle(context)),
                            const SizedBox(height: 6),
                            AuthRedAccent(text: l.loginSubtitle),
                            const SizedBox(height: AppSpacing.h40),
                            AuthFormCard(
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
                                      validator: (v) => v == null || !v.contains('@')
                                          ? l.errorEmailInvalid : null,
                                    ),
                                    const SizedBox(height: 14),
                                    AppField(
                                      controller: _passCtrl,
                                      label: l.fieldPassword,
                                      icon: Icons.lock_outline_rounded,
                                      obscure: _obscure,
                                      suffixIcon: GestureDetector(
                                        onTap: () => setState(() => _obscure = !_obscure),
                                        child: Icon(
                                          _obscure ? Icons.visibility_off_outlined
                                                   : Icons.visibility_outlined,
                                          color: c.soft, size: 20),
                                      ),
                                      validator: (v) => v == null || v.length < 6
                                          ? l.errorPasswordMin : null,
                                    ),
                                    const SizedBox(height: AppSpacing.xxl),
                                    AppPrimaryButton(
                                      label: l.loginButton,
                                      loading: state is AuthLoading,
                                      onTap: () {
                                        if (_formKey.currentState!.validate()) {
                                          ctx.read<AuthBloc>().add(LoginRequested(
                                            email: _emailCtrl.text.trim(),
                                            password: _passCtrl.text,
                                          ));
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Center(
                              child: GestureDetector(
                                onTap: () => ctx.go('/register'),
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: c.muted),
                                    children: [
                                      TextSpan(text: l.loginNoAccount),
                                      TextSpan(text: l.loginSignUp,
                                          style: TextStyle(color: c.accentUi, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
