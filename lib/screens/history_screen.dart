import 'dart:io';

import 'package:flutter/material.dart';

import '../data/images.dart';
import '../data/options.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';
import 'recipe_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final all = AppState.I.history;
        final items = all.where((s) {
          if (_filter == 'All') return true;
          if (_filter == 'Favourites') return s.favorite;
          return s.mealType == _filter;
        }).toList();
        final t = Theme.of(context).textTheme;
        final filters = ['All', 'Favourites', ...mealTypes.map((m) => m.name).where((n) => all.any((s) => s.mealType == n))];

        return SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Bites', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const Text('Every recipe you picked, with date & time', style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 16),
                      Row(children: [
                        _stat('🍳', '${all.length}', 'Recipes cooked', AppColors.brandGradient),
                        const SizedBox(width: 12),
                        _stat('❤️', '${all.where((s) => s.favorite).length}', 'Favourites', AppColors.freshGradient),
                      ]),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final f in filters)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: PickChip(label: f, selected: _filter == f, onTap: () => setState(() => _filter = f)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverFillRemaining(hasScrollBody: false, child: _empty(all.isEmpty))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  sliver: SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final s = items[i];
                      final showHeader = i == 0 || dayLabel(items[i - 1].savedAt) != dayLabel(s.savedAt);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showHeader)
                            Padding(
                              padding: const EdgeInsets.only(top: 14, bottom: 8),
                              child: Text(dayLabel(s.savedAt),
                                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.muted)),
                            ),
                          _tile(s),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _stat(String emoji, String value, String label, Gradient g) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(gradient: g, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ]),
        ),
      );

  Widget _thumb(SavedRecipe s) {
    final p = s.imagePath;
    if (p != null && File(p).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(File(p), width: 84, height: 84, fit: BoxFit.cover),
      );
    }
    return NetImage(s.recipe.imageUrl, width: 84, height: 84, radius: 16);
  }

  Widget _tile(SavedRecipe s) {
    final meal = mealByName(s.mealType);
    return Dismissible(
      key: ValueKey(s.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(22)),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        final index = AppState.I.history.indexOf(s);
        AppState.I.deleteSaved(s.id);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Removed "${s.recipe.name}"'),
          action: SnackBarAction(label: 'Undo', onPressed: () => AppState.I.insertSaved(index, s)),
        ));
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => RecipeDetailScreen(recipe: s.recipe, saved: s),
          )),
          child: WhiteCard(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                _thumb(s),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.recipe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('${meal.emoji} ${s.mealType}${s.recipe.cuisine.isNotEmpty ? ' · ${s.recipe.cuisine}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.event_rounded, size: 13, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(formatDateTime(s.savedAt),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
                        ),
                      ]),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => AppState.I.toggleFavorite(s.id),
                  icon: Icon(
                    s.favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: s.favorite ? Colors.redAccent : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(bool none) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(child: NetImage(FoodImages.emptyHistory, width: 150, height: 150)),
            const SizedBox(height: 18),
            Text(none ? 'No bites yet' : 'Nothing here',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              none ? 'Recipes you choose will appear here with the date and time.' : 'Try a different filter.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            if (none) ...[
              const SizedBox(height: 18),
              GradientButton(label: 'Find a recipe', icon: Icons.auto_awesome, onPressed: () => HomeShell.goToTab(0)),
            ],
          ],
        ),
      );
}
