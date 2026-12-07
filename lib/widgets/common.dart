import 'package:flutter/material.dart';

import '../data/options.dart';
import '../theme.dart';

/// Network image with a soft gradient placeholder and graceful fallback.
class NetImage extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final double radius;
  final BoxFit fit;
  const NetImage(this.url, {super.key, this.height, this.width, this.radius = 0, this.fit = BoxFit.cover});

  Widget _placeholder({bool error = false}) => Container(
        height: height,
        width: width,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFFFE3D3), Color(0xFFFFF3EA)]),
        ),
        alignment: Alignment.center,
        child: Icon(error ? Icons.restaurant : Icons.ramen_dining,
            color: AppColors.primary.withValues(alpha: 0.45), size: 36),
      );

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        height: height,
        width: width,
        fit: fit,
        gaplessPlayback: true,
        frameBuilder: (c, child, frame, sync) => sync
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 400),
                child: child,
              ),
        loadingBuilder: (c, child, p) => p == null ? child : _placeholder(),
        errorBuilder: (c, e, s) => _placeholder(error: true),
      ),
    );
  }
}

/// The NextBite emblem (fork & knife ringed with vegetables) on a white rounded tile.
class BiteLogo extends StatelessWidget {
  final double size;
  final Color biteColor; // kept for API compatibility
  const BiteLogo({super.key, this.size = 72, this.biteColor = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Image.asset('assets/logo_emblem.png', fit: BoxFit.contain, filterQuality: FilterQuality.high),
    );
  }
}

/// The full NextBite logo with wordmark and tagline ("Recipes from Your Fridge & Time").
class FullLogo extends StatelessWidget {
  final double height;
  final bool card;
  const FullLogo({super.key, this.height = 160, this.card = false});

  @override
  Widget build(BuildContext context) {
    final img = Image.asset('assets/logo_full.png', height: height, fit: BoxFit.contain, filterQuality: FilterQuality.high);
    if (!card) return img;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: height * 0.14, vertical: height * 0.08),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(height * 0.18),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 30, offset: const Offset(0, 12)),
        ],
      ),
      child: img,
    );
  }
}

class Wordmark extends StatelessWidget {
  final double size;
  final Color color;
  const Wordmark({super.key, this.size = 34, this.color = AppColors.ink});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontSize: size,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: color,
            ),
        children: const [
          TextSpan(text: 'Next'),
          TextSpan(text: 'Bite', style: TextStyle(color: AppColors.primary)),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  const SectionTitle(this.title, {super.key, this.subtitle, this.icon, this.trailing});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (subtitle != null)
                  Text(subtitle!, style: t.bodySmall?.copyWith(color: AppColors.muted)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Selectable pill with emoji.
class PickChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? emoji;
  final Color color;
  const PickChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.emoji,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? color : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: selected ? color : AppColors.line, width: 1.3),
        boxShadow: selected
            ? [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4))]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (emoji != null) ...[Text(emoji!, style: const TextStyle(fontSize: 15)), const SizedBox(width: 6)],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.ink,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 4),
                const Icon(Icons.check_rounded, size: 15, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip-style multi-select for a list of options plus custom additions.
class MultiPick extends StatelessWidget {
  final List<Opt> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final Color color;
  const MultiPick({super.key, required this.options, required this.selected, required this.onChanged, this.color = AppColors.primary});

  @override
  Widget build(BuildContext context) {
    final labels = options.map((o) => o.label.toLowerCase()).toSet();
    final custom = selected.where((s) => !labels.contains(s.toLowerCase())).toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          PickChip(
            label: o.label,
            emoji: o.emoji,
            color: color,
            selected: selected.any((s) => s.toLowerCase() == o.label.toLowerCase()),
            onTap: () {
              final next = [...selected];
              final i = next.indexWhere((s) => s.toLowerCase() == o.label.toLowerCase());
              i >= 0 ? next.removeAt(i) : next.add(o.label);
              onChanged(next);
            },
          ),
        for (final c in custom)
          PickChip(
            label: c,
            emoji: '✍️',
            color: color,
            selected: true,
            onTap: () => onChanged([...selected]..remove(c)),
          ),
      ],
    );
  }
}

/// Text field + Add button used for ingredients, spices, dairy.
class AddField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onAdd;
  final IconData icon;
  const AddField({super.key, required this.hint, required this.onAdd, this.icon = Icons.add_rounded});

  @override
  State<AddField> createState() => _AddFieldState();
}

class _AddFieldState extends State<AddField> {
  final _c = TextEditingController();

  void _submit() {
    final parts = _c.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    for (final p in parts) {
      widget.onAdd(p[0].toUpperCase() + p.substring(1));
    }
    _c.clear();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _c,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: const Icon(Icons.edit_note_rounded, color: AppColors.muted),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 54,
          child: FilledButton.icon(
            onPressed: _submit,
            icon: Icon(widget.icon),
            label: const Text('Add'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18)),
          ),
        ),
      ],
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final Gradient gradient;
  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.gradient = AppColors.brandGradient,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled || loading ? 1 : 0.5,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: enabled ? onPressed : null,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, color: Colors.white), const SizedBox(width: 8)],
                        Text(label,
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final bool dark;
  const InfoPill(this.icon, this.text, {super.key, this.color = AppColors.primary, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: dark ? Colors.black.withValues(alpha: 0.45) : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: dark ? Colors.white : color),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: dark ? Colors.white : color)),
        ],
      ),
    );
  }
}

class WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const WhiteCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}
