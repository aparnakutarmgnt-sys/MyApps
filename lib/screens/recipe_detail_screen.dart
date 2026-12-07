import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../services/gemini_service.dart';
import '../services/image_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final SearchCriteria? criteria;
  final SavedRecipe? saved;
  const RecipeDetailScreen({super.key, required this.recipe, this.criteria, this.saved});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

enum _ImgState { idle, generating, done, failed }

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Recipe _r = widget.recipe;
  String? _savedId;
  bool _loading = false;
  GeminiException? _error;
  final Set<int> _doneSteps = {};
  final Set<int> _haveItems = {};

  Uint8List? _aiBytes;
  String? _aiPath;
  _ImgState _img = _ImgState.idle;
  String? _imgError;

  @override
  void initState() {
    super.initState();
    final s = widget.saved;
    if (s != null) {
      _savedId = s.id;
      _aiPath = s.imagePath;
      if (_aiPath != null && File(_aiPath!).existsSync()) {
        _img = _ImgState.done;
      } else {
        _aiPath = null;
      }
      if (!_r.hasDetail) _loadDetail();
    } else {
      _saveAndLoad();
    }
  }

  Future<void> _saveAndLoad() async {
    final saved = await AppState.I.saveRecipe(_r, widget.criteria?.mealType ?? 'Meal');
    _savedId = saved.id;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Added to My Bites · ${formatDateTime(saved.savedAt)}'),
        duration: const Duration(seconds: 2),
      ));
    }
    if (AppState.I.aiImages) _generateImage();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await GeminiService.detail(_r, widget.criteria);
      if (_savedId != null) await AppState.I.updateSaved(_savedId!, d);
      if (!mounted) return;
      setState(() {
        _r = d;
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

  Future<void> _generateImage() async {
    if (!AppState.I.hasApiKey) return;
    setState(() {
      _img = _ImgState.generating;
      _imgError = null;
    });
    try {
      final bytes = await RecipeImageService.generate(_r);
      String? path;
      if (_savedId != null) {
        path = await RecipeImageService.save(_savedId!, bytes);
        await AppState.I.setSavedImage(_savedId!, path);
      }
      if (!mounted) return;
      setState(() {
        _aiBytes = bytes;
        _aiPath = path;
        _img = _ImgState.done;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _img = _ImgState.failed;
        _imgError = e.toString();
      });
    }
  }

  void _restart() {
    AppState.I.restartSearch();
    Navigator.of(context).popUntil((r) => r.isFirst);
    HomeShell.goToTab(0);
  }

  Widget _heroImage() {
    if (_aiBytes != null) return Image.memory(_aiBytes!, fit: BoxFit.cover, gaplessPlayback: true);
    if (_aiPath != null) return Image.file(File(_aiPath!), fit: BoxFit.cover);
    return NetImage(_r.imageUrl);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.bg,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              if (_r.hasDetail)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      tooltip: 'Copy recipe',
                      icon: const Icon(Icons.copy_rounded, color: AppColors.ink, size: 20),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _r.toShareText()));
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(content: Text('Recipe copied — paste it anywhere to share')));
                      },
                    ),
                  ),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 700),
                    child: KeyedSubtree(key: ValueKey('${_img.name}$_aiPath'), child: _heroImage()),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withValues(alpha: 0.25), Colors.transparent, Colors.black.withValues(alpha: 0.75)],
                        stops: const [0, 0.4, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _imageBadge(),
                        const SizedBox(height: 8),
                        Text(_r.name,
                            style: t.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800, height: 1.1)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_r.description, style: t.bodyLarge?.copyWith(color: AppColors.muted, height: 1.45)),
                  const SizedBox(height: 16),
                  _statsRow(),
                  if (_loading) _loadingBlock(),
                  if (_error != null) _errorBlock(),
                  if (_r.hasDetail) ..._detailBlocks(t),
                  const SizedBox(height: 24),
                  GradientButton(label: 'Start a new search', icon: Icons.restart_alt_rounded, onPressed: _restart),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        HomeShell.goToTab(1);
                      },
                      icon: const Icon(Icons.menu_book_rounded),
                      label: const Text('Go to My Bites'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageBadge() {
    switch (_img) {
      case _ImgState.generating:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            SizedBox(width: 8),
            Text('Gemini is painting your dish…', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
        );
      case _ImgState.done:
        return const InfoPill(Icons.auto_awesome, 'AI-generated photo', dark: true);
      case _ImgState.failed:
      case _ImgState.idle:
        if (!AppState.I.hasApiKey) return const SizedBox.shrink();
        return GestureDetector(
          onTap: _generateImage,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(_img == _ImgState.failed ? Icons.refresh_rounded : Icons.auto_awesome, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text(_img == _ImgState.failed ? 'Retry AI photo' : 'Generate AI photo',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        );
    }
  }

  Widget _statsRow() {
    Widget stat(String emoji, String value, String label) => Expanded(
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ]),
        );
    return WhiteCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Row(children: [
        stat('⏱️', '${_r.minutes} min', 'Total'),
        stat('🍽️', '${_r.servings}', 'Servings'),
        stat('🔥', _r.calories > 0 ? '${_r.calories}' : '—', 'kcal'),
        stat('📶', _r.difficulty, 'Level'),
      ]),
    );
  }

  Widget _loadingBlock() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 14),
            Text('Writing your step-by-step recipe…', style: TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Widget _errorBlock() => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: WhiteCard(
          child: Column(children: [
            const Text('😕', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 6),
            Text(_error!.message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _loadDetail, icon: const Icon(Icons.refresh), label: const Text('Try again')),
          ]),
        ),
      );

  List<Widget> _detailBlocks(TextTheme t) {
    final r = _r;
    return [
      if (r.prepMinutes > 0 || r.cookMinutes > 0)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(spacing: 8, children: [
            InfoPill(Icons.content_cut_rounded, 'Prep ${r.prepMinutes} min'),
            InfoPill(Icons.local_fire_department_rounded, 'Cook ${r.cookMinutes} min', color: AppColors.primaryDeep),
            if (r.cuisine.isNotEmpty) InfoPill(Icons.public_rounded, r.cuisine, color: AppColors.accent),
          ]),
        ),
      SectionTitle('Ingredients', subtitle: 'Tick what you\'ve got ready · ${_haveItems.length}/${r.ingredients.length}', icon: Icons.shopping_basket_rounded),
      WhiteCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(children: [
          for (var i = 0; i < r.ingredients.length; i++)
            CheckboxListTile(
              dense: true,
              value: _haveItems.contains(i),
              activeColor: AppColors.accent,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (v) => setState(() => v == true ? _haveItems.add(i) : _haveItems.remove(i)),
              title: Text(r.ingredients[i].item,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: _haveItems.contains(i) ? TextDecoration.lineThrough : null,
                  )),
              secondary: Text(r.ingredients[i].quantity,
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
            ),
        ]),
      ),
      SectionTitle('Method', subtitle: 'Tap a step when it\'s done', icon: Icons.format_list_numbered_rounded),
      for (var i = 0; i < r.steps.length; i++) _stepTile(i, r.steps[i]),
      if (r.tips.isNotEmpty) ...[
        const SectionTitle('Chef\'s tips', icon: Icons.lightbulb_rounded),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFFFF4D6), borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final tip in r.tips)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('💡 '),
                    Expanded(child: Text(tip, style: const TextStyle(height: 1.4))),
                  ]),
                ),
            ],
          ),
        ),
      ],
      if (r.nutrition.isNotEmpty) ...[
        const SectionTitle('Nutrition per serving', icon: Icons.monitor_heart_rounded),
        Row(children: [
          for (final e in r.nutrition.entries.take(4))
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(children: [
                  Text(e.value, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.accent)),
                  Text(e.key, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ]),
              ),
            ),
        ]),
      ],
      if (r.pairings.isNotEmpty) ...[
        const SectionTitle('Serve it with', icon: Icons.dinner_dining_rounded),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final p in r.pairings) Chip(label: Text(p), backgroundColor: Colors.white, side: const BorderSide(color: AppColors.line)),
        ]),
      ],
      if (r.storage.isNotEmpty) ...[
        const SectionTitle('Leftovers', icon: Icons.kitchen_rounded),
        Text(r.storage, style: const TextStyle(color: AppColors.muted, height: 1.4)),
      ],
    ];
  }

  Widget _stepTile(int i, String text) {
    final done = _doneSteps.contains(i);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => done ? _doneSteps.remove(i) : _doneSteps.add(i)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: done ? AppColors.accent.withValues(alpha: 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: done ? AppColors.accent : AppColors.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: done ? AppColors.freshGradient : AppColors.brandGradient,
                  shape: BoxShape.circle,
                ),
                child: done
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                    : Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    style: TextStyle(
                      height: 1.45,
                      color: done ? AppColors.muted : AppColors.ink,
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
