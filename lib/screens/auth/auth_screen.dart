import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/ambient_circle_background.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/glass_card.dart';
import '../main_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _obscurePassword = true;
  double _shakeOffset = 0;

  Future<void> _configureApi() async {
    final controller = TextEditingController(text: DioClient.instance.baseUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Connect to Paisio service'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'On a real phone, enter your computer\'s Wi-Fi address or hosted API URL.'),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'API address',
              hintText: '192.168.1.20:8000/api',
            ),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, '__reset__'),
              child: const Text('Use default')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('Save & retry')),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    if (result == '__reset__') {
      await DioClient.instance.resetBaseUrl();
    } else if (result.trim().isNotEmpty) {
      await DioClient.instance.setBaseUrl(result);
    } else {
      return;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _shake() {
    setState(() => _shakeOffset = 8);
    Future.delayed(100.ms, () {
      if (mounted) setState(() => _shakeOffset = -8);
    });
    Future.delayed(200.ms, () {
      if (mounted) setState(() => _shakeOffset = 0);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return _shake();
    final auth = context.read<AuthProvider>();
    final success = _isSignUp
        ? await auth.register(
            username: _usernameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text)
        : await auth.login(
            username: _usernameCtrl.text.trim(), password: _passwordCtrl.text);
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: 450.ms,
        pageBuilder: (_, animation, __) =>
            FadeTransition(opacity: animation, child: const MainShell()),
      ));
    } else {
      _shake();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: AmbientCircleBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: AnimatedContainer(
                duration: 120.ms,
                transform: Matrix4.translationValues(_shakeOffset, 0, 0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: GlassCard(
                    borderRadius: 28,
                    color: theme.brightness == Brightness.dark
                        ? const Color(0xFF141932).withValues(alpha: 0.84)
                        : Colors.white.withValues(alpha: 0.82),
                    padding: const EdgeInsets.all(32),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PaisioLogo(size: 42),
                          const SizedBox(height: 30),
                          Text(
                              _isSignUp
                                  ? 'Create your account'
                                  : 'Welcome back',
                              style: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                              _isSignUp
                                  ? 'Start tracking income, expenses, and budgets.'
                                  : 'Sign in to open your dashboard.',
                              style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 13)),
                          const SizedBox(height: 22),
                          Form(
                              key: _formKey,
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _field(
                                        label: 'Username',
                                        controller: _usernameCtrl,
                                        icon: Icons.person_outline_rounded,
                                        validator: (value) => value == null ||
                                                value.trim().isEmpty
                                            ? 'Enter your username'
                                            : null),
                                    if (_isSignUp) ...[
                                      const SizedBox(height: 14),
                                      _field(
                                          label: 'Email',
                                          controller: _emailCtrl,
                                          icon: Icons.mail_outline_rounded,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: (value) => value == null ||
                                                  !value.contains('@')
                                              ? 'Enter a valid email'
                                              : null)
                                    ],
                                    const SizedBox(height: 14),
                                    _field(
                                        label: 'Password',
                                        controller: _passwordCtrl,
                                        icon: Icons.lock_outline_rounded,
                                        obscure: _obscurePassword,
                                        validator: (value) => value == null ||
                                                value.length < 8
                                            ? 'Password must be at least 8 characters'
                                            : null,
                                        suffix: IconButton(
                                            icon: Icon(_obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined),
                                            onPressed: () => setState(() =>
                                                _obscurePassword =
                                                    !_obscurePassword))),
                                    if (auth.errorMessage != null)
                                      Padding(
                                          padding:
                                              const EdgeInsets.only(top: 12),
                                          child: Text(auth.errorMessage!,
                                              style: const TextStyle(
                                                  color: AppColors.expense,
                                                  fontSize: 12.5,
                                                  fontWeight:
                                                      FontWeight.w600))),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                        height: 50,
                                        child: FilledButton(
                                            onPressed:
                                                auth.isLoading ? null : _submit,
                                            style: FilledButton.styleFrom(
                                                backgroundColor: AppColors.ctaBg(
                                                    theme.brightness ==
                                                        Brightness.dark),
                                                foregroundColor: AppColors.ctaFg(
                                                    theme.brightness ==
                                                        Brightness.dark),
                                                shape: const StadiumBorder(),
                                                elevation: 4,
                                                shadowColor: Colors.black
                                                    .withValues(alpha: 0.28)),
                                            child: auth.isLoading
                                                ? SizedBox.square(
                                                    dimension: 20,
                                                    child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: AppColors.ctaFg(
                                                            theme.brightness ==
                                                                Brightness.dark)))
                                                : Text(_isSignUp ? 'Create account' : 'Sign in',
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800)))),
                                  ])),
                          const SizedBox(height: 18),
                          Center(
                              child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                Text(
                                    _isSignUp
                                        ? 'Already have an account? '
                                        : 'New to Paisio? ',
                                    style: TextStyle(
                                        fontSize: 12.5,
                                        color: theme
                                            .colorScheme.onSurfaceVariant)),
                                TextButton(
                                    onPressed: () =>
                                        setState(() => _isSignUp = !_isSignUp),
                                    style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 2)),
                                    child: Text(
                                        _isSignUp ? 'Sign in' : 'Create one',
                                        style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800)))
                              ])),
                        ]),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: .06, end: 0, curve: Curves.easeOutCubic),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.settings_rounded, size: 22),
                  tooltip: 'Configure API address',
                  onPressed: _configureApi,
                  style: IconButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
          {required String label,
          required TextEditingController controller,
          required IconData icon,
          required String? Function(String?) validator,
          TextInputType? keyboardType,
          bool obscure = false,
          Widget? suffix}) =>
      TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(icon, size: 20),
              suffixIcon: suffix));
}
