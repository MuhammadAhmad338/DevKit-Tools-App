import 'state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:devkittoolsapp/theme/app_theme.dart' show AppTheme;
import 'package:devkittoolsapp/screens/app_shell.dart' show AppShell;
import 'package:devkittoolsapp/screens/splash_screen.dart' show SplashScreen;
import 'package:devkittoolsapp/screens/overview_screen.dart'
    show OverviewScreen;
import 'package:devkittoolsapp/screens/getstarted_screen.dart'
    show GetStartedScreen;
import 'package:devkittoolsapp/services/subscription_service.dart'
    show SubscriptionService;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SubscriptionService.configure();

  final appState = AppState();
  await appState.load();

  // Enable subscription features if RevenueCat was configured successfully
  if (SubscriptionService.isConfigured) {
    appState.subscriptionsEnabled = true;
  }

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
        initialRoute: state.hasCompletedOnboarding ? '/splash' : '/overview',
        routes: {
          '/splash': (context) => const SplashScreen(child: AppShell()),
          '/overview': (context) => const OverviewScreen(),
          '/getstarted': (context) => const GetStartedScreen(),
          '/home': (context) => const SplashScreen(child: AppShell()),
        },
      ),
    ),
  );
}
