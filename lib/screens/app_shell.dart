
import 'home_screen.dart';
import 'ai_chat_screen.dart';
import 'subscription_screen.dart';
import '../services/subscription_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  static const pages = [
    HomeScreen(),
    HomeScreen(favoritesOnly: true),
    AiChatScreen(),
  ];
  static const titles = ['DevKit Tools', 'Favorites', 'DevKit AI'];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                LucideIcons.terminal,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              titles[index],
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          if (!state.isPremium && SubscriptionService.isConfigured)
            IconButton(
              tooltip: 'Upgrade to Premium',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                );
              },
              icon: const Icon(LucideIcons.crown, color: AppTheme.brand),
            ),
          IconButton(
            tooltip: 'Theme: ${state.themeMode.name}',
            onPressed: state.cycleTheme,
            icon: Icon(switch (state.themeMode) {
              ThemeMode.light => LucideIcons.sun,
              ThemeMode.dark => LucideIcons.moon,
              ThemeMode.system => LucideIcons.monitor,
            }),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(LucideIcons.grid2x2),
            selectedIcon: Icon(LucideIcons.grid2x2),
            label: 'Tools',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.star),
            selectedIcon: Icon(LucideIcons.star),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.sparkles),
            selectedIcon: Icon(LucideIcons.sparkles),
            label: 'AI Chat',
          ),
        ],
      ),
    );
  }
}
