import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/storage/secure_storage_service.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/screens/auth_screens.dart';
import 'screens/shell.dart';
import 'theme.dart';
import 'screens/intro.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final storage = SecureStorageService();
  final auth = AuthController(storage);
  runApp(ChangeNotifierProvider.value(value: auth, child: const InterViaApp()));
  auth.initialize();
}

class InterViaApp extends StatelessWidget {
  const InterViaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'interVia',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _AuthRoot(),
      );
}

class _AuthRoot extends StatelessWidget {
  const _AuthRoot();
  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthController>().status;
    return switch (status) {
      AuthStatus.loading => const Scaffold(
          backgroundColor: AppColors.bg,
          body:
              Center(child: CircularProgressIndicator(color: AppColors.green))),
      AuthStatus.intro => const SplashScreen(),
      AuthStatus.authenticated => const MainShell(),
      AuthStatus.unauthenticated => const LoginScreen(),
    };
  }
}
