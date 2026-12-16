import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../../../../core/errors/auth_exception.dart';
import '../../../../core/network/auth_flow_diagnostics.dart';
import '../../../../theme.dart';
import '../../../../widgets.dart';

Widget _authScaffold({required Widget child, bool logo = true}) => Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Stack(children: [
            const Positioned(top: 4, left: 4, child: BackArrow()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(children: [
                  const SizedBox(height: 14),
                  if (logo) const LogoWordmark(size: 40),
                  child,
                ]),
              ),
            ),
          ]),
        ),
      ),
    );

void _message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

String? _emailError(String value) {
  if (value.trim().isEmpty) return 'Enter your email address.';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? _passwordError(String value) {
  if (value.isEmpty) return 'Enter your password.';
  if (value.length < 8 ||
      !RegExp(r'[A-Z]').hasMatch(value) ||
      !RegExp(r'[a-z]').hasMatch(value) ||
      !RegExp(r'\d').hasMatch(value)) {
    return 'Use 8+ characters with uppercase, lowercase, and a number.';
  }
  return null;
}

class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});
  @override
  Widget build(BuildContext context) => _authScaffold(
        child: Column(children: [
          const SizedBox(height: 90),
          Text('Let’s Get Started',
              style: AppText.heading(40, color: AppColors.green)),
          const SizedBox(height: 14),
          Text('Create account now\nLogin if you already have account',
              textAlign: TextAlign.center, style: AppText.sub(19)),
          const SizedBox(height: 22),
          PillButton(
              label: 'Login',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()))),
          const SizedBox(height: 12),
          PillButton(
              label: 'Sign up',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SignUpScreen()))),
          const SizedBox(height: 16),
          const OrDivider(),
          const SizedBox(height: 16),
          const SocialButtons(),
        ]),
      );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool remember = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    AuthFlowDiagnostics.stage(1, 'Login button pressed', success: true);
    if (!_formKey.currentState!.validate()) {
      AuthFlowDiagnostics.stage(2, 'Login form validation completed',
          success: false, detail: 'validation errors present');
      return;
    }
    AuthFlowDiagnostics.stage(2, 'Login form validation completed',
        success: true, detail: 'required fields and email format valid');
    try {
      await context
          .read<AuthController>()
          .login(_email.text, _password.text, remember);
      if (mounted) {
        AuthFlowDiagnostics.stage(12, 'Authenticated navigation requested',
            success: true, detail: 'replacing protected navigation history');
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (error) {
      AuthFlowDiagnostics.stage(12, 'Authenticated navigation requested',
          success: false,
          detail: error is AuthException
              ? error.message
              : 'errorType=${error.runtimeType}');
      if (mounted) _message(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthController>().busy;
    return _authScaffold(
        child: Form(
            key: _formKey,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 28),
              Center(
                  child: Text('Log In',
                      style: AppText.heading(40, color: AppColors.green))),
              const SizedBox(height: 10),
              Center(
                  child: Text(
                      'Hi welcome back!\nPlease log in to access your account.',
                      textAlign: TextAlign.center,
                      style: AppText.sub(19))),
              const SizedBox(height: 12),
              const FieldLabel('E-mail Address'),
              PillField(
                  keyboard: TextInputType.emailAddress,
                  icon: Icons.mail_outline_rounded,
                  controller: _email,
                  enabled: !busy,
                  hint: 'Enter your email',
                  validator: (value) => _emailError(value ?? '')),
              const SizedBox(height: 12),
              const FieldLabel('Password'),
              PillField(
                  icon: Icons.lock_outline_rounded,
                  controller: _password,
                  password: true,
                  enabled: !busy,
                  hint: 'Enter your password',
                  validator: (value) => value == null || value.isEmpty
                      ? 'Enter your password.'
                      : null),
              const SizedBox(height: 12),
              Row(children: [
                GestureDetector(
                    onTap: busy
                        ? null
                        : () => setState(() => remember = !remember),
                    child: Row(children: [
                      Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(width: 2.5),
                              color: remember ? AppColors.ink : null),
                          child: remember
                              ? const Icon(Icons.check,
                                  size: 15, color: Colors.white)
                              : null),
                      const SizedBox(width: 8),
                      Text('Remember me?', style: AppText.body(17)),
                    ])),
                const Spacer(),
                GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen())),
                    child: Text('Forget Password?',
                        style: AppText.body(17, color: AppColors.green))),
              ]),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Text('When selected, remembers you for up to 7 days.',
                    style: AppText.body(13, color: AppColors.grey)),
              ),
              const SizedBox(height: 12),
              _AuthButton(
                  label: 'Log in',
                  icon: Icons.arrow_forward,
                  busy: busy,
                  onTap: _submit),
              const SizedBox(height: 14),
              const OrDivider(),
              const SizedBox(height: 14),
              const SocialButtons(),
              const SizedBox(height: 32),
              Center(
                  child: GestureDetector(
                      onTap: busy
                          ? null
                          : () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SignUpScreen())),
                      child: RichText(
                          text: TextSpan(style: AppText.body(18), children: [
                        const TextSpan(text: 'Don’t have an account? '),
                        TextSpan(
                            text: 'Sign up',
                            style: AppText.body(18, color: AppColors.green)),
                      ])))),
              const SizedBox(height: 24),
            ])));
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await context
          .read<AuthController>()
          .register(_name.text, _email.text, _password.text);
      if (!mounted) return;
      _message(context, 'Account created. Please log in.');
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } catch (error) {
      if (mounted) _message(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthController>().busy;
    return _authScaffold(
        child: Form(
            key: _formKey,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 18),
              Center(
                  child: Text('Sign up',
                      style: AppText.heading(40, color: AppColors.green))),
              const SizedBox(height: 10),
              Center(
                  child: Text(
                      'Let\'s keep it quick, just few steps and\nyou\'re in!',
                      textAlign: TextAlign.center,
                      style: AppText.sub(19))),
              const SizedBox(height: 12),
              const FieldLabel('Full Name'),
              PillField(
                  icon: Icons.person_outline_rounded,
                  controller: _name,
                  enabled: !busy,
                  hint: 'Enter your full name',
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter your full name.'
                      : null),
              const SizedBox(height: 12),
              const FieldLabel('E-mail Address'),
              PillField(
                  icon: Icons.mail_outline_rounded,
                  keyboard: TextInputType.emailAddress,
                  controller: _email,
                  enabled: !busy,
                  hint: 'Enter your email',
                  validator: (v) => _emailError(v ?? '')),
              const SizedBox(height: 12),
              const FieldLabel('Password'),
              PillField(
                  icon: Icons.lock_outline_rounded,
                  controller: _password,
                  password: true,
                  enabled: !busy,
                  hint: 'Create a password',
                  validator: (v) => _passwordError(v ?? '')),
              const SizedBox(height: 12),
              const FieldLabel('Confirm Password'),
              PillField(
                  icon: Icons.lock_outline_rounded,
                  controller: _confirm,
                  password: true,
                  enabled: !busy,
                  hint: 'Confirm your password',
                  validator: (v) =>
                      v != _password.text ? 'Passwords do not match.' : null),
              const SizedBox(height: 16),
              _AuthButton(
                  label: 'Sign up',
                  icon: Icons.arrow_forward,
                  busy: busy,
                  onTap: _submit),
              const SizedBox(height: 14),
              const OrDivider(),
              const SizedBox(height: 14),
              const SocialButtons(),
              const SizedBox(height: 18),
              Center(
                  child: GestureDetector(
                      onTap: busy
                          ? null
                          : () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const LoginScreen())),
                      child: RichText(
                          text: TextSpan(style: AppText.body(18), children: [
                        const TextSpan(text: 'Have an account? '),
                        TextSpan(
                            text: 'Log in',
                            style: AppText.body(18, color: AppColors.green)),
                      ])))),
              const SizedBox(height: 24),
            ])));
  }
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
          body: AppBackground(
              child: SafeArea(
                  child: Stack(children: [
        const Positioned(top: 4, left: 4, child: BackArrow()),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: LayoutBuilder(builder: (context, constraints) {
              final compact = MediaQuery.sizeOf(context).height < 700;
              return SingleChildScrollView(
                  child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(children: [
                        const SizedBox(height: 14),
                        Text('Forget Password',
                            style: AppText.heading(38, color: AppColors.green)),
                        const SizedBox(height: 10),
                        Text('Password reset is coming soon.',
                            style: AppText.sub(19)),
                        SizedBox(height: compact ? 14 : 28),
                        Mascot('thinking', height: compact ? 190 : 270),
                        const SizedBox(height: 12),
                        const FieldLabel('E-mail Address'),
                        const PillField(
                            icon: Icons.mail_outline_rounded,
                            hint: 'Enter your email',
                            enabled: false),
                        const SizedBox(height: 16),
                        PillButton(
                            label: 'Coming soon',
                            onTap: () => _message(context,
                                'Password reset is not available yet.')),
                        SizedBox(height: compact ? 12 : 28),
                      ])));
            })),
      ]))));
}

class CheckInboxScreen extends StatelessWidget {
  const CheckInboxScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
          body: AppBackground(
              child: SafeArea(
                  child: Stack(children: [
        const Positioned(top: 4, left: 4, child: BackArrow()),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: LayoutBuilder(builder: (context, constraints) {
              final compact = MediaQuery.sizeOf(context).height < 700;
              return SingleChildScrollView(
                  child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(children: [
                        SizedBox(height: compact ? 30 : 54),
                        Text('Check your Inbox',
                            textAlign: TextAlign.center,
                            style: AppText.heading(38, color: AppColors.green)),
                        const SizedBox(height: 12),
                        Text(
                            'Password reset is coming soon. No email has been sent.',
                            textAlign: TextAlign.center,
                            style: AppText.sub(19)),
                        SizedBox(height: compact ? 8 : 20),
                        Mascot('checklist', height: compact ? 250 : 320),
                        const SizedBox(height: 12),
                        PillButton(
                            label: 'Back to login',
                            onTap: () => Navigator.of(context)
                                .popUntil((route) => route.isFirst)),
                        SizedBox(height: compact ? 18 : 30),
                      ])));
            })),
      ]))));
}

class _AuthButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool busy;
  final VoidCallback onTap;
  const _AuthButton(
      {required this.label,
      required this.icon,
      required this.busy,
      required this.onTap});
  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.center, children: [
        PillButton(label: label, icon: icon, onTap: busy ? null : onTap),
        if (busy)
          const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5)),
      ]);
}
