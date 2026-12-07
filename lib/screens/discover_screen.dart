import 'package:flutter/material.dart';

import '../data/images.dart';
import '../data/options.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'results_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const _steps = [
    (label: 'Meal', icon: Icons.schedule_rounded),
    (label: 'Pantry', icon: Icons.kitchen_rounded),
    (label: 'Method', icon: Icons.local_fire_department_rounded),
    (label: 'Flavour', icon: Icons.spa_rounded),
    (label: 'Review', icon: Icons.checklist_rounded),
  ];

  int _step = 0;
  late SearchCriteria _c;
  late int _resetSeen;
  final _notes = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _c = SearchCriteria.initial(mealForNow(), AppState.I.pantry);
    _resetSeen = AppState.I.searchResetToken;
    AppState.I.addListener(_onState);
  }

  void _onState() {
    if (AppState.I.searchResetToken != _resetSeen) {
      _resetSeen = AppState.I.searchResetToken;
      setState(() {
        _c = SearchCriteria.initial(mealForNow(), AppState.I.pantry);
        _notes.clear();
        _step = 0;
      });
    }
  }

  @override
  void dispose() {
    AppState.I.removeListener(_onState);
    _notes.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _go(int s) {
    setState(() => _step = s.clamp(0, _steps.length - 1));
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _find() {
    if (_c.ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one ingredient from your kitchen first 🥕')),
      );
      _go(1);
      return;
    }
    _c.notes = _notes.text;
    AppState.I.savePantry(_c.ingredients);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultsScreen(criteria: _c.copy())));
  }

  void _addTo(List<String> list, String v) {
    if (list.any((e) => e.toLowerCase() == v.toLowerCase())) return;
    setState(() => list.add(v));
  }

  @override
  Widget build(BuildContext context) {
    final user = AppState.I.user;
    final t = Theme.of(context).textTheme;
    final hour = DateTime.now().hour;
    final greet = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$greet, ${user?.firstName ?? 'Chef'} 👋',
                          style: t.bodyMedium?.copyWith(color: AppColors.muted)),
                      Text('What\'s your next bite?',
                          style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                const BiteLogo(size: 42, biteColor: AppColors.bg),
              ],
            ),
          ),
          _StepBar(steps: _steps, current: _step, onTap: _go),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(a),
                  child: child,
                ),
              ),
              child: SingleChildScrollView(
                key: ValueKey(_step),
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: switch (_step) {
                  0 => _mealStep(),
                  1 => _pantryStep(),
                  2 => _methodStep(),
                  3 => _flavourStep(),
                  _ => _reviewStep(),
                },
              ),
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    final last = _step == _steps.length - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.line.withValues(alpha: 0.8))),
      ),
      child: Row(
        children: [
          if (_step > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SizedBox(
                width: 56,
                child: OutlinedButton(
                  onPressed: () => _go(_step - 1),
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            ),
          Expanded(
            child: GradientButton(
              label: last ? 'Find recipes' : 'Next · ${_steps[_step + 1].label}',
              icon: last ? Icons.auto_awesome : Icons.arrow_forward_rounded,
              onPressed: last ? _find : () => _go(_step + 1),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Step 1: meal ----------------
  Widget _mealStep() {
    final meal = mealByName(_c.mealType);
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Stack(
          children: [
            NetImage(meal.image, height: 190, width: double.infinity, radius: 24),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoPill(Icons.access_time_rounded, meal.window, dark: true),
                  const SizedBox(height: 6),
                  Text('${meal.emoji}  ${meal.name}',
                      style: t.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                  Text(meal.blurb, style: t.bodyMedium?.copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        const SectionTitle('Type of meal', subtitle: 'We picked one based on the time — change it anytime', icon: Icons.restaurant_menu_rounded),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _c.mealType,
              isExpanded: true,
              borderRadius: BorderRadius.circular(16),
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: [
                for (final m in mealTypes)
                  DropdownMenuItem(
                    value: m.name,
                    child: Row(
                      children: [
                        Text(m.emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text(m.window, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _c.mealType = v ?? _c.mealType),
            ),
          ),
        ),
        SectionTitle(
          'Type of recipe',
          subtitle: 'Indian, Continental, Asian… pick a cuisine',
          icon: Icons.public_rounded,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(20)),
            child: Text('${cuisineEmoji(_c.cuisine)} ${_c.cuisine}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 12)),
          ),
        ),
        for (final g in cuisineGroups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(g.key.toUpperCase(),
                style: const TextStyle(fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w700, color: AppColors.muted)),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: g.value.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final o = g.value[i];
                return PickChip(
                  label: o.label,
                  emoji: o.emoji,
                  selected: _c.cuisine == o.label,
                  onTap: () => setState(() => _c.cuisine = o.label),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
        ],
        const SectionTitle('Diet', icon: Icons.eco_rounded),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in diets)
              PickChip(
                label: d,
                color: AppColors.accent,
                selected: _c.diet == d,
                onTap: () => setState(() => _c.diet = d),
              ),
          ],
        ),
        const SectionTitle('Time available', icon: Icons.timer_rounded),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in timeOptions)
              PickChip(
                label: m >= 90 ? '90+ min' : '$m min',
                selected: _c.maxMinutes == m,
                onTap: () => setState(() => _c.maxMinutes = m),
              ),
          ],
        ),
        const SectionTitle('Servings', icon: Icons.groups_rounded),
        WhiteCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Text('🍽️', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Text('${_c.servings} ${_c.servings == 1 ? 'person' : 'people'}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: _c.servings > 1 ? () => setState(() => _c.servings--) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                onPressed: _c.servings < 12 ? () => setState(() => _c.servings++) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Step 2: pantry ----------------
  Widget _pantryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Stack(
          children: [
            NetImage(FoodImages.ingredientsHero, height: 130, width: double.infinity, radius: 24),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.black.withValues(alpha: 0.1),
                  ]),
                ),
                padding: const EdgeInsets.all(18),
                alignment: Alignment.centerLeft,
                child: const Text(
                  'What\'s in your\nkitchen today?',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.15),
                ),
              ),
            ),
          ],
        ),
        const SectionTitle('Add ingredients',
            subtitle: 'Type and tap Add — separate several with commas', icon: Icons.add_shopping_cart_rounded),
        AddField(hint: 'e.g. paneer, capsicum', onAdd: (v) => _addTo(_c.ingredients, v)),
        const SizedBox(height: 12),
        if (_c.ingredients.isEmpty)
          WhiteCard(
            child: Row(
              children: const [
                Text('🧺', style: TextStyle(fontSize: 28)),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Your basket is empty. Add items above or tap the quick picks below.',
                      style: TextStyle(color: AppColors.muted)),
                ),
              ],
            ),
          )
        else
          WhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Your basket · ${_c.ingredients.length}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() => _c.ingredients.clear()),
                      child: const Text('Clear all'),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final i in _c.ingredients)
                      Chip(
                        avatar: Text(emojiFor(i)),
                        label: Text(i),
                        backgroundColor: AppColors.soft,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onDeleted: () => setState(() => _c.ingredients.remove(i)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        for (final g in ingredientGroups.entries) ...[
          SectionTitle(g.key, icon: switch (g.key) {
            'Vegetables' => Icons.grass_rounded,
            'Proteins' => Icons.egg_rounded,
            'Grains & staples' => Icons.rice_bowl_rounded,
            _ => Icons.apple_rounded,
          }),
          MultiPick(
            options: g.value,
            selected: _c.ingredients,
            onChanged: (v) => setState(() => _c.ingredients = v),
          ),
        ],
      ],
    );
  }

  // ---------------- Step 3: method ----------------
  Widget _methodStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Cooking method',
            subtitle: 'Pick one or more — or skip and we\'ll choose', icon: Icons.local_fire_department_rounded),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            for (final m in cookMethods) _methodTile(m),
          ],
        ),
        const SectionTitle('Your cooking skill', icon: Icons.school_rounded),
        Wrap(
          spacing: 8,
          children: [
            for (final s in skillLevels)
              PickChip(label: s, selected: _c.skill == s, onTap: () => setState(() => _c.skill = s)),
          ],
        ),
      ],
    );
  }

  Widget _methodTile(CookMethod m) {
    final sel = _c.methods.contains(m.name);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: sel ? AppColors.brandGradient : null,
        color: sel ? null : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: sel ? Colors.transparent : AppColors.line),
        boxShadow: [
          BoxShadow(
            color: sel ? AppColors.primary.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => sel ? _c.methods.remove(m.name) : _c.methods.add(m.name)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(m.icon, color: sel ? Colors.white : AppColors.primary, size: 26),
                    const Spacer(),
                    Icon(sel ? Icons.check_circle_rounded : Icons.circle_outlined,
                        color: sel ? Colors.white : AppColors.line, size: 20),
                  ],
                ),
                const Spacer(),
                Text(m.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700, color: sel ? Colors.white : AppColors.ink)),
                Text(m.hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: sel ? Colors.white70 : AppColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Step 4: flavour ----------------
  Widget _flavourStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Spice level', icon: Icons.whatshot_rounded),
        SegmentedButton<String>(
          segments: [
            for (final s in spiceLevels)
              ButtonSegment(value: s, label: Text(s, style: const TextStyle(fontSize: 12))),
          ],
          selected: {_c.spiceLevel},
          showSelectedIcon: false,
          onSelectionChanged: (v) => setState(() => _c.spiceLevel = v.first),
        ),
        const SectionTitle('Spices you have', subtitle: 'Tap to select · add your own below', icon: Icons.spa_rounded),
        MultiPick(options: spiceOptions, selected: _c.spices, onChanged: (v) => setState(() => _c.spices = v)),
        const SizedBox(height: 10),
        AddField(hint: 'Add another spice', onAdd: (v) => _addTo(_c.spices, v)),
        const SectionTitle('Dairy products', icon: Icons.icecream_rounded),
        MultiPick(
          options: dairyOptions,
          selected: _c.dairy,
          color: AppColors.accent,
          onChanged: (v) => setState(() => _c.dairy = v),
        ),
        const SizedBox(height: 10),
        AddField(hint: 'Add other dairy', onAdd: (v) => _addTo(_c.dairy, v)),
        const SectionTitle('Oils, sauces & extras', icon: Icons.liquor_rounded),
        MultiPick(options: extraOptions, selected: _c.extras, onChanged: (v) => setState(() => _c.extras = v)),
      ],
    );
  }

  // ---------------- Step 5: review ----------------
  Widget _reviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Goals', subtitle: 'Optional — helps tailor the ideas', icon: Icons.flag_rounded),
        MultiPick(
          options: goalOptions,
          selected: _c.goals,
          color: AppColors.accent,
          onChanged: (v) => setState(() => _c.goals = v),
        ),
        const SectionTitle('Allergies / avoid', icon: Icons.health_and_safety_rounded),
        MultiPick(
          options: allergyOptions,
          selected: _c.allergies,
          color: Colors.redAccent,
          onChanged: (v) => setState(() => _c.allergies = v),
        ),
        const SectionTitle('Anything else?', icon: Icons.chat_bubble_rounded),
        TextField(
          controller: _notes,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'e.g. "no mushrooms", "something crispy", "use leftover rice"'),
        ),
        const SectionTitle('Your order for the chef', icon: Icons.receipt_long_rounded),
        WhiteCard(
          child: Column(
            children: [
              _summaryRow('🕒', 'Meal', '${_c.mealType} · ${_c.servings} servings · ≤${_c.maxMinutes} min', 0),
              _summaryRow('🧺', 'Ingredients', _c.ingredients.isEmpty ? 'None yet — tap to add' : _c.ingredients.join(', '), 1),
              _summaryRow('🔥', 'Method', _c.methods.isEmpty ? 'Chef\'s choice' : _c.methods.join(', '), 2),
              _summaryRow('🌶️', 'Spices', _c.spices.isEmpty ? 'Basic' : _c.spices.join(', '), 3),
              _summaryRow('🧀', 'Dairy', _c.dairy.isEmpty ? 'None' : _c.dairy.join(', '), 3),
              _summaryRow('🌍', 'Style', '${_c.cuisine} · ${_c.diet} · ${_c.spiceLevel}', 0, last: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String emoji, String title, String value, int step, {bool last = false}) {
    return InkWell(
      onTap: () => _go(step),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const Icon(Icons.edit_rounded, size: 16, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  final List<({String label, IconData icon})> steps;
  final int current;
  final ValueChanged<int> onTap;
  const _StepBar({required this.steps, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: i <= current ? AppColors.brandGradient : null,
                        color: i <= current ? null : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: i <= current ? Colors.transparent : AppColors.line),
                      ),
                      child: Icon(
                        i < current ? Icons.check_rounded : steps[i].icon,
                        size: 18,
                        color: i <= current ? Colors.white : AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      steps[i].label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                        color: i == current ? AppColors.primary : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
