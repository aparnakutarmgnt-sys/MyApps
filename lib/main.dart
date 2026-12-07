import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.I.load();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const NextBiteApp());
}

class NextBiteApp extends StatelessWidget {
  const NextBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NextBite',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          child: AppState.I.user == null
              ? const WelcomeScreen(key: ValueKey('welcome'))
              : const HomeShell(key: ValueKey('home')),
        ),
      ),
    );
  }
}
