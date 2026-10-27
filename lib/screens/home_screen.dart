import 'tool_screen.dart';
import '../models/dev_tool.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tool_card.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.favoritesOnly = false});
  final bool favoritesOnly;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';
  ToolCategory? category;

  void _open(DevTool tool) {
    AppStateScope.of(context).recordTool(tool.id);
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ToolScreen(tool: tool)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final filtered = toolsCatalog.where((tool) {
      final matchesFavorite =
          !widget.favoritesOnly || state.favorites.contains(tool.id);
      final matchesCategory = category == null || tool.category == category;
      final needle = query.toLowerCase();
      final matchesQuery =
          tool.title.toLowerCase().contains(needle) ||
          tool.description.toLowerCase().contains(needle);
      return matchesFavorite && matchesCategory && matchesQuery;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!widget.favoritesOnly) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: Theme.of(context).brightness == Brightness.dark
                            ? [
                                const Color(0xFF13222D),
                                const Color(0xFF0F172A),
                              ]
                            : [
                                const Color(0xFF0284C7),
                                const Color(0xFF06B6D4),
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppTheme.brand.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.brand.withValues(alpha: .12),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.sparkles, size: 11, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'OFFLINE DEVELOPER SUITE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Developer tools,\nright in your pocket.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Fast, secure, and private on-device utilities.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                SizedBox(
                  height: 44,
                  child: TextField(
                    onChanged: (value) => setState(() => query = value),
                    style: Theme.of(context).textTheme.bodyMedium,
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(LucideIcons.search, size: 19),
                      prefixIconConstraints: BoxConstraints(minWidth: 42),
                      hintText: 'Search tools…',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All'),
                          selected: category == null,
                          onSelected: (_) => setState(() => category = null),
                        ),
                      ),
                      ...ToolCategory.values.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(item.label),
                            selected: category == item,
                            onSelected: (_) => setState(() => category = item),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (!widget.favoritesOnly && state.history.isNotEmpty) ...[
                  Text(
                    'Recently used',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: state.history.map((id) {
                        final tool = toolsCatalog.firstWhere(
                          (candidate) => candidate.id == id,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            avatar: Icon(
                              tool.icon,
                              size: 17,
                              color: AppTheme.toolColor(context, tool.color),
                            ),
                            label: Text(tool.title),
                            onPressed: () => _open(tool),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Text(
                  widget.favoritesOnly ? 'Favorites' : 'All tools',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
        if (filtered.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  widget.favoritesOnly
                      ? 'Star a tool to keep it close.'
                      : 'No tools match your search.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisExtent: 148,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final tool = filtered[index];
                return ToolCard(
                  tool: tool,
                  favorite: state.favorites.contains(tool.id),
                  onTap: () => _open(tool),
                  onFavorite: () => state.toggleFavorite(tool.id),
                );
              }, childCount: filtered.length),
            ),
          ),
      ],
    );
  }
}
