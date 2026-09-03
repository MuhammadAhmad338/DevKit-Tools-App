import 'app.dart';
import 'state/app_state.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.load();
  runApp(DevKitToolsApp(state: appState));
}
