import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/images.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _key = TextEditingController(text: AppState.I.usingBuildKey ? '' : AppState.I.apiKey);
  late final _model = TextEditingController(text: AppState.I.model);
  late final _imgModel = TextEditingController(text: AppState.I.imageModel);
  bool _show = false;

  static const _keyUrl = 'https://aistudio.google.com/apikey';

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    _imgModel.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = AppState.I;
    await s.setApiKey(_key.text);
    await s.setModel(_model.text);
    await s.setImageModel(_imgModel.text);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('AI settings saved ✅')));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final s = AppState.I;
        final u = s.user;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                NetImage(FoodImages.profileHero, height: 190, width: double.infinity),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withValues(alpha: 0.2), Colors.black.withValues(alpha: 0.6)],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  bottom: -40,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.bg, shape: BoxShape.circle),
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(gradient: AppColors.brandGradient, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(u?.initials ?? 'NB',
                          style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(u?.name ?? '', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  InfoPill(Icons.verified_rounded, 'Signed in with ${u?.provider ?? 'Email'}', color: AppColors.accent),
                  const SizedBox(height: 14),
                  WhiteCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(children: [
                      ListTile(leading: const Icon(Icons.mail_rounded, color: AppColors.primary), title: Text(u?.email ?? ''), subtitle: const Text('Email')),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.line),
                      ListTile(leading: const Icon(Icons.phone_rounded, color: AppColors.primary), title: Text(u?.phone ?? ''), subtitle: const Text('Phone')),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.line),
                      ListTile(
                        leading: const Icon(Icons.restaurant_menu_rounded, color: AppColors.primary),
                        title: Text('${s.history.length} recipes saved'),
                        subtitle: Text('${s.pantry.length} items remembered in your pantry'),
                      ),
                    ]),
                  ),
                  const SectionTitle('AI settings', subtitle: 'Powered by Google Gemini', icon: Icons.auto_awesome),
                  WhiteCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(s.hasApiKey ? Icons.check_circle_rounded : Icons.error_rounded,
                              color: s.hasApiKey ? AppColors.accent : Colors.orange, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            s.hasApiKey
                                ? (s.usingBuildKey ? 'Using built-in API key' : 'API key connected')
                                : 'No API key yet',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _key,
                          obscureText: !_show,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            labelText: 'Gemini API key',
                            prefixIcon: const Icon(Icons.key_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(_show ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                              onPressed: () => setState(() => _show = !_show),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _model,
                          autocorrect: false,
                          decoration: const InputDecoration(labelText: 'Recipe model', prefixIcon: Icon(Icons.memory_rounded)),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _imgModel,
                          autocorrect: false,
                          decoration: const InputDecoration(labelText: 'Image model', prefixIcon: Icon(Icons.image_rounded)),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: s.aiImages,
                          activeThumbColor: AppColors.primary,
                          onChanged: s.setAiImages,
                          title: const Text('AI photo of selected recipe', style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: const Text('Generates a picture of your dish with Gemini'),
                        ),
                        const SizedBox(height: 4),
                        Text.rich(
                          TextSpan(children: [
                            const TextSpan(text: 'Get a free key at '),
                            TextSpan(text: _keyUrl, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                          ]),
                          style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(const ClipboardData(text: _keyUrl));
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(content: Text('Link copied — open it in your browser')));
                            },
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy link'),
                          ),
                        ),
                        GradientButton(label: 'Save AI settings', icon: Icons.save_rounded, onPressed: _save),
                      ],
                    ),
                  ),
                  const SectionTitle('Account', icon: Icons.settings_rounded),
                  WhiteCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(children: [
                      ListTile(
                        leading: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                        title: const Text('Clear My Bites history'),
                        onTap: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('Clear history?'),
                              content: const Text('This removes all saved recipes and AI photos from this device.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Clear')),
                              ],
                            ),
                          );
                          if (ok == true) await AppState.I.clearHistory();
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.line),
                      ListTile(
                        leading: const Icon(Icons.logout_rounded, color: AppColors.ink),
                        title: const Text('Log out'),
                        onTap: AppState.I.logOut,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  const Center(child: FullLogo(height: 90)),
                  const SizedBox(height: 4),
                  const Center(child: Text('NextBite v1.0 · Food photos: Unsplash', style: TextStyle(color: AppColors.muted, fontSize: 12))),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
