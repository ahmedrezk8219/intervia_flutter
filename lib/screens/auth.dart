import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

void _goHome(BuildContext c) =>
    Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_) => const MainShell()), (r) => false);

Widget _authScaffold({required Widget child, bool logo = true}) => Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Stack(children: [
            Positioned(top: 4, left: 4, child: Builder(builder: (c) => const BackArrow())),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SingleChildScrollView(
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

class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});
  @override
  Widget build(BuildContext context) => _authScaffold(
        child: Column(children: [
          const SizedBox(height: 90),
          Text('Let’s Get Started', style: AppText.heading(40, color: AppColors.green)),
          const SizedBox(height: 14),
          Text('Create account now\nLogin if you already have account', textAlign: TextAlign.center, style: AppText.sub(19)),
          const SizedBox(height: 22),
          PillButton(label: 'Login', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()))),
          const SizedBox(height: 12),
          PillButton(label: 'Sign up', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen()))),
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
  bool remember = false;
  @override
  Widget build(BuildContext context) => _authScaffold(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 28),
          Center(child: Text('Log In', style: AppText.heading(40, color: AppColors.green))),
          const SizedBox(height: 10),
          Center(child: Text('Hi welcome back!\nPlease log in to access your account.', textAlign: TextAlign.center, style: AppText.sub(19))),
          const SizedBox(height: 12),
          const FieldLabel('E-mail Address'),
          const PillField(icon: Icons.mail_outline_rounded, initial: 'pefiji2275@kruat.com', keyboard: TextInputType.emailAddress),
          const SizedBox(height: 12),
          const FieldLabel('Password'),
          const PillField(icon: Icons.lock_outline_rounded, initial: '****************', password: true),
          const SizedBox(height: 12),
          Row(children: [
            GestureDetector(
              onTap: () => setState(() => remember = !remember),
              child: Row(children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(width: 2.5), color: remember ? AppColors.ink : null),
                  child: remember ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
                ),
                const SizedBox(width: 8),
                Text('Remember me?', style: AppText.body(17)),
              ]),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
              child: Text('Forget Password?', style: AppText.body(17, color: AppColors.green)),
            ),
          ]),
          const SizedBox(height: 12),
          PillButton(label: 'Log in', icon: Icons.arrow_forward, onTap: () => _goHome(context)),
          const SizedBox(height: 14),
          const OrDivider(),
          const SizedBox(height: 14),
          const SocialButtons(),
          const SizedBox(height: 40),
          Center(
            child: GestureDetector(
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
              child: RichText(text: TextSpan(style: AppText.body(18), children: [
                const TextSpan(text: 'Don’t have an account? '),
                TextSpan(text: 'Sign up', style: AppText.body(18, color: AppColors.green)),
              ])),
            ),
          ),
          const SizedBox(height: 24),
        ]),
      );
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});
  @override
  Widget build(BuildContext context) => _authScaffold(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 18),
          Center(child: Text('Sign up', style: AppText.heading(40, color: AppColors.green))),
          const SizedBox(height: 10),
          Center(child: Text('Let\'s keep it quick, just few steps and\nyou\'re in!', textAlign: TextAlign.center, style: AppText.sub(19))),
          const SizedBox(height: 12),
          const FieldLabel('Full Name'),
          const PillField(icon: Icons.person_outline_rounded, initial: 'Arlene H. Conley'),
          const SizedBox(height: 12),
          const FieldLabel('E-mail Address'),
          const PillField(icon: Icons.mail_outline_rounded, initial: 'pefiji2275@kruat.com', keyboard: TextInputType.emailAddress),
          const SizedBox(height: 12),
          const FieldLabel('Password'),
          const PillField(icon: Icons.lock_outline_rounded, initial: '****************', password: true),
          const SizedBox(height: 16),
          PillButton(label: 'Sign up', icon: Icons.arrow_forward, onTap: () => _goHome(context)),
          const SizedBox(height: 14),
          const OrDivider(),
          const SizedBox(height: 14),
          const SocialButtons(),
          const SizedBox(height: 18),
          Center(
            child: GestureDetector(
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: RichText(text: TextSpan(style: AppText.body(18), children: [
                const TextSpan(text: 'Have an account? '),
                TextSpan(text: 'Log in', style: AppText.body(18, color: AppColors.green)),
              ])),
            ),
          ),
          const SizedBox(height: 24),
        ]),
      );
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
                child: Column(children: [
                  const SizedBox(height: 14),
                  Text('Forget Password', style: AppText.heading(38, color: AppColors.green)),
                  const SizedBox(height: 10),
                  Text('Enter your Email to reset password', style: AppText.sub(19)),
                  const Spacer(),
                  const Mascot('thinking', height: 300),
                  const Spacer(),
                  const Align(alignment: Alignment.centerLeft, child: FieldLabel('E-mail Address')),
                  const PillField(icon: Icons.mail_outline_rounded, initial: 'pefiji2275@kruat.com'),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('Registration by mobile number?', style: AppText.body(17, color: AppColors.green)),
                  ),
                  const SizedBox(height: 14),
                  PillButton(
                    label: 'Send link',
                    icon: Icons.arrow_forward,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckInboxScreen())),
                  ),
                  const SizedBox(height: 150),
                ]),
              ),
            ]),
          ),
        ),
      );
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
                child: Column(children: [
                  const SizedBox(height: 130),
                  Text('Check your Inbox', style: AppText.heading(38, color: AppColors.green)),
                  const SizedBox(height: 12),
                  Text('We’ve sent a password reset link to\nyour Email address.', textAlign: TextAlign.center, style: AppText.sub(19)),
                  const Spacer(),
                  const Mascot('checklist', height: 320),
                  const Spacer(),
                  PillButton(label: 'Back to login', onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => r.isFirst)),
                  const SizedBox(height: 150),
                ]),
              ),
            ]),
          ),
        ),
      );
}
