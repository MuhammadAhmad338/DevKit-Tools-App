import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.system;
  final Set<String> favorites = {};
  final List<String> history = [];
  bool hasCompletedOnboarding = false;
  bool isPremium = false;
  bool subscriptionsEnabled = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    themeMode = switch (prefs.getString('theme')) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    favorites.addAll(prefs.getStringList('favorites') ?? const []);
    history.addAll(prefs.getStringList('history') ?? const []);
    hasCompletedOnboarding = prefs.getBool('onboarding_complete') ?? false;
    isPremium = prefs.getBool('is_premium') ?? false;
    subscriptionsEnabled = prefs.getBool('subscriptions_enabled') ?? false;
  }

  Future<void> cycleTheme() async {
    themeMode = switch (themeMode) {
      ThemeMode.system => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.light => ThemeMode.system,
    };
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', themeMode.name);
  }

  Future<void> toggleFavorite(String id) async {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', favorites.toList());
  }

  Future<void> recordTool(String id) async {
    history.remove(id);
    history.insert(0, id);
    if (history.length > 8) history.removeLast();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('history', history);
  }

  Future<void> completeOnboarding() async {
    hasCompletedOnboarding = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
  }

  Future<void> setPremium(bool value) async {
    isPremium = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium', value);
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required super.notifier,
    required super.child,
  });
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found');
    return scope!.notifier!;
  }
}
