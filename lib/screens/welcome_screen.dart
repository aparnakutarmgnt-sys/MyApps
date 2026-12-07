import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/images.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, AuthMode mode, {String provider = 'Email'}) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => AuthScreen(mode: mode, provider: provider)));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: Stack(
          children: [
            Positioned.fill(child: NetImage(FoodImages.welcome)),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      Colors.black.withValues(alpha: 0.55),
                      Colors.black.withValues(alpha: 0.9),
                    ],
                    stops: const [0, 0.45, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(child: FullLogo(height: 170, card: true)),
                            const Spacer(),
                            const SizedBox(height: 20),
                            Text(
                              'Cook something\namazing tonight.',
                              style: t.displaySmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Tell us what\'s in your kitchen — NextBite\'s AI chef turns it into delicious recipes in seconds.',
                              style: t.bodyLarge?.copyWith(color: Colors.white70, height: 1.4),
                            ),
                            const SizedBox(height: 18),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                InfoPill(Icons.kitchen_rounded, 'Use what you have', dark: true),
                                InfoPill(Icons.auto_awesome, 'AI recipe ideas', dark: true),
                                InfoPill(Icons.history_rounded, 'Meal diary', dark: true),
                              ],
                            ),
                            const SizedBox(height: 26),
                            _SocialButton(
                              label: 'Continue with Google',
                              leading: const _GoogleG(),
                              background: Colors.white,
                              foreground: AppColors.ink,
                              onTap: () => _open(context, AuthMode.signUp, provider: 'Google'),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _SocialButton(
                                    label: 'Facebook',
                                    leading: const Icon(Icons.facebook, color: Colors.white),
                                    background: const Color(0xFF1877F2),
                                    foreground: Colors.white,
                                    onTap: () => _open(context, AuthMode.signUp, provider: 'Facebook'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _SocialButton(
                                    label: 'Apple',
                                    leading: const Icon(Icons.apple, color: Colors.white),
                                    background: Colors.black,
                                    foreground: Colors.white,
                                    border: Colors.white24,
                                    onTap: () => _open(context, AuthMode.signUp, provider: 'Apple'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Expanded(child: Divider(color: Colors.white24)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text('or', style: t.bodySmall?.copyWith(color: Colors.white60)),
                                ),
                                const Expanded(child: Divider(color: Colors.white24)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            GradientButton(
                              label: 'Sign up with email',
                              icon: Icons.mail_rounded,
                              onPressed: () => _open(context, AuthMode.signUp),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: TextButton(
                                onPressed: () => _open(context, AuthMode.logIn),
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Already have an account? ',
                                    style: const TextStyle(color: Colors.white70),
                                    children: const [
                                      TextSpan(
                                        text: 'Log in',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final Widget leading;
  final Color background;
  final Color foreground;
  final Color? border;
  final VoidCallback onTap;
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: border == null ? null : Border.all(color: border!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              leading,
              const SizedBox(width: 10),
              Text(label, style: TextStyle(color: foreground, fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const SweepGradient(
        colors: [Color(0xFF4285F4), Color(0xFF34A853), Color(0xFFFBBC05), Color(0xFFEA4335), Color(0xFF4285F4)],
      ).createShader(r),
      child: const Text('G', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
    );
  }
}
