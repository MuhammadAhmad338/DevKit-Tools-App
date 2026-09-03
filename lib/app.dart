import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'screens/app_shell.dart';
import 'screens/splash_screen.dart';
import 'package:flutter/material.dart';

class DevKitToolsApp extends StatelessWidget {
  const DevKitToolsApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => AppStateScope(
    notifier: state,
    child: ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'DevKit Tools',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: state.themeMode,
        home: const SplashScreen(child: AppShell()),
      ),
    ),
  );
}
