import 'state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:devkittoolsapp/theme/app_theme.dart' show AppTheme;
import 'package:devkittoolsapp/screens/app_shell.dart' show AppShell;
import 'package:devkittoolsapp/screens/splash_screen.dart' show SplashScreen;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.load();
  runApp(DevKitToolsApp(state: appState));
}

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
