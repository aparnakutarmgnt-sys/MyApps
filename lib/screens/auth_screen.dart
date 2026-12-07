import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum AuthMode { signUp, logIn }

class AuthScreen extends StatefulWidget {
  final AuthMode mode;
  final String provider;
  const AuthScreen({super.key, required this.mode, this.provider = 'Email'});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  String _code = '+91';
  bool _busy = false;
  late AuthMode _mode = widget.mode;

  static const _codes = ['+91', '+1', '+44', '+61', '+971', '+65', '+49', '+81'];

  bool get _social => widget.provider != 'Email' && _mode == AuthMode.signUp;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final s = AppState.I;
    String? error;
    if (_mode == AuthMode.signUp) {
      await Future.delayed(const Duration(milliseconds: 500));
      await s.signUp(UserProfile(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: '$_code ${_phone.text.trim()}',
        provider: widget.provider,
        createdAt: DateTime.now(),
      ));
    } else {
      error = await s.logIn(_email.text, _phone.text);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final signUp = _mode == AuthMode.signUp;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: FullLogo(height: 130)),
                const SizedBox(height: 18),
                Text(
                  signUp ? (_social ? 'Almost there!' : 'Create your account') : 'Welcome back 👋',
                  style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  signUp
                      ? (_social
                          ? 'You\'re continuing with ${widget.provider}. New users just need to add an email and phone number.'
                          : 'Join NextBite to save your recipes and meal history.')
                      : 'Log in with the email and phone number you signed up with.',
                  style: t.bodyMedium?.copyWith(color: AppColors.muted, height: 1.4),
                ),
                if (_social) ...[
                  const SizedBox(height: 14),
                  InfoPill(Icons.verified_user_rounded, 'Signing in with ${widget.provider}', color: AppColors.accent),
                ],
                const SizedBox(height: 26),
                if (signUp) ...[
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_rounded)),
                    validator: (v) => (v ?? '').trim().length < 2 ? 'Please enter your name' : null,
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_rounded)),
                  validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch((v ?? '').trim())
                      ? null
                      : 'Enter a valid email',
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (signUp) ...[
                      Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _code,
                            borderRadius: BorderRadius.circular(16),
                            items: [for (final c in _codes) DropdownMenuItem(value: c, child: Text(c))],
                            onChanged: (v) => setState(() => _code = v ?? _code),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Phone number', prefixIcon: Icon(Icons.phone_rounded)),
                        validator: (v) {
                          final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                          return d.length < 7 || d.length > 15 ? 'Enter a valid phone number' : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                GradientButton(
                  label: signUp ? 'Create account' : 'Log in',
                  icon: Icons.arrow_forward_rounded,
                  loading: _busy,
                  onPressed: _submit,
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _mode = signUp ? AuthMode.logIn : AuthMode.signUp),
                    child: Text(signUp ? 'Already have an account? Log in' : 'New here? Create an account'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'By continuing you agree to NextBite\'s Terms & Privacy Policy. Your details stay on this device.',
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
