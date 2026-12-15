import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import 'screens/intro.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const InterViaApp());
}

class InterViaApp extends StatelessWidget {
  const InterViaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'interVia',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const SplashScreen(),
      );
}
