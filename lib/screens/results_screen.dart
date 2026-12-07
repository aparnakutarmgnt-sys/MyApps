import 'dart:async';

import 'package:flutter/material.dart';

import '../data/options.dart';
import '../models.dart';
import '../services/gemini_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';
import 'recipe_detail_screen.dart';

class ResultsScreen extends StatefulWidget {
  final SearchCriteria criteria;
  const ResultsScreen({super.key, required this.criteria});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  List<Recipe> _recipes = [];
  final Set<String> _seen = {};
  bool _loading = true;
  GeminiException? _error;
  String? _selected;
  int _round = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await GeminiService.suggest(widget.criteria, exclude: _seen);
      if (!mounted) return;
      setState(() {
        _recipes = r;
        _loading = false;
      });
    } on GeminiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _moreIdeas() {
    _seen.addAll(_recipes.map((r) => r.name));
    setState(() {
      _recipes = [];
      _selected = null;
      _round++;
    });
    _load();
  }

  Future<void> _select(Recipe r) async {
    setState(() => _selected = r.name);
    // Re-opening a recipe already picked in this search reuses its saved entry.
    final existing = AppState.I.history.where((s) => s.recipe.name == r.name).firstOrNull;
    final reuse = existing != null && DateTime.now().difference(existing.savedAt).inHours < 3;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => reuse
          ? RecipeDetailScreen(recipe: existing!.recipe, criteria: widget.criteria, saved: existing)
          : RecipeDetailScreen(recipe: r, criteria: widget.criteria),
    ));
  }

  void _restart() {
    AppState.I.restartSearch();
    Navigator.of(context).popUntil((r) => r.isFirst);
    HomeShell.goToTab(0);
  }

  @override
  Widget build(BuildContext context) {
    final meal = mealByName(widget.criteria.mealType);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe ideas'),
        actions: [
          IconButton(tooltip: 'Restart search', onPressed: _restart, icon: const Icon(Icons.restart_alt_rounded)),
        ],
      ),
      body: _loading
          ? _LoadingChef(meal: meal)
          : _error != null
              ? _ErrorView(error: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    Text(
                      '${meal.emoji} ${_recipes.length} ${meal.name.toLowerCase()} ideas for you'
                      '${_round > 1 ? ' · round $_round' : ''}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    const Text('Tick the one you\'d like to cook to get the full recipe.',
                        style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 14),
                    for (final r in _recipes)
                      _RecipeCard(recipe: r, selected: _selected == r.name, onSelect: () => _select(r)),
                    const SizedBox(height: 6),
                    WhiteCard(
                      child: Column(
                        children: [
                          const Text('🤔 Not feeling these?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 4),
                          const Text('Clear these and get a completely different set.',
                              textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                          const SizedBox(height: 12),
                          GradientButton(
                            label: 'Show me new ideas',
                            icon: Icons.refresh_rounded,
                            gradient: AppColors.freshGradient,
                            onPressed: _moreIdeas,
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _restart,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: const Text('Restart search'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final bool selected;
  final VoidCallback onSelect;
  const _RecipeCard({required this.recipe, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final r = recipe;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? AppColors.primary : Colors.transparent, width: 2),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onSelect,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                    child: NetImage(r.imageUrl, height: 170, width: double.infinity),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Wrap(spacing: 6, children: [
                      InfoPill(Icons.timer_outlined, '${r.minutes} min', dark: true),
                      if (r.calories > 0) InfoPill(Icons.local_fire_department_outlined, '${r.calories} kcal', dark: true),
                    ]),
                  ),
                  Positioned(
                    right: 10,
                    top: 8,
                    child: Container(
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Checkbox(
                        value: selected,
                        shape: const CircleBorder(),
                        activeColor: AppColors.primary,
                        onChanged: (_) => onSelect(),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.15)),
                    const SizedBox(height: 6),
                    Text(r.description, style: t.bodyMedium?.copyWith(color: AppColors.muted, height: 1.35)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      if (r.cuisine.isNotEmpty) InfoPill(Icons.public_rounded, r.cuisine, color: AppColors.accent),
                      InfoPill(Icons.signal_cellular_alt_rounded, r.difficulty),
                      if (r.method.isNotEmpty) InfoPill(Icons.local_fire_department_rounded, r.method, color: AppColors.primaryDeep),
                    ]),
                    if (r.uses.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text.rich(TextSpan(children: [
                        const TextSpan(text: '✅ Uses: ', style: TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: r.uses.join(', ')),
                      ])),
                    ],
                    if (r.missing.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text.rich(TextSpan(children: [
                        const TextSpan(text: '🛒 Optional: ', style: TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: r.missing.join(', ')),
                      ])),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(selected ? 'Selected — view recipe' : 'Tick to cook this',
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingChef extends StatefulWidget {
  final MealType meal;
  const _LoadingChef({required this.meal});

  @override
  State<_LoadingChef> createState() => _LoadingChefState();
}

class _LoadingChefState extends State<_LoadingChef> {
  static const _lines = [
    'Raiding your pantry…',
    'Sharpening the knives…',
    'Tasting the masala…',
    'Asking the AI chef…',
    'Plating up ideas…',
  ];
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1600), (_) => setState(() => _i = (_i + 1) % _lines.length));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ClipOval(child: NetImage(widget.meal.image, width: 170, height: 170)),
              const SizedBox(
                width: 190,
                height: 190,
                child: CircularProgressIndicator(strokeWidth: 4, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 28),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(_lines[_i],
                key: ValueKey(_i),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 6),
          const Text('Gemini is crafting recipes from your ingredients',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final GeminiException error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error.needsKey ? '🔑' : '🍳', style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 12),
            Text(error.needsKey ? 'Connect your AI chef' : 'Something went wrong',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(error.message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 22),
            if (error.needsKey)
              GradientButton(
                label: 'Open AI settings',
                icon: Icons.key_rounded,
                onPressed: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  HomeShell.goToTab(2);
                },
              )
            else
              GradientButton(label: 'Try again', icon: Icons.refresh_rounded, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
