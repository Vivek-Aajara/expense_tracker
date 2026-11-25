import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/ambient_circle_background.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/sun_moon_toggle.dart';
import '../dashboard/dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController(text: 'Vivek Aajara');
  final _emailCtrl = TextEditingController(text: 'vivek@ledgerly.app');
  final _passwordCtrl = TextEditingController(text: 'password123');

  bool _isSignUp = false;
  bool _obscurePassword = true;
  double _shakeOffset = 0.0;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _triggerShakeAnimation() {
    setState(() => _shakeOffset = 10.0);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _shakeOffset = -10.0);
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _shakeOffset = 5.0);
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _shakeOffset = 0.0);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      _triggerShakeAnimation();
      return;
    }

    final authProvider = context.read<AuthProvider>();
    bool success;

    if (_isSignUp) {
      success = await authProvider.register(
        username: _usernameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    } else {
      success = await authProvider.login(
        username: _usernameCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    }

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, anim, __) => FadeTransition(
            opacity: anim,
            child: const DashboardScreen(),
          ),
        ),
      );
    } else if (mounted) {
      _triggerShakeAnimation();
    }
  }

  bool get _hasMinLength => _passwordCtrl.text.length >= 8;
  bool get _hasNonNumeric => RegExp(r'[a-zA-Z]').hasMatch(_passwordCtrl.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: AmbientCircleBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar with Sun/Moon Toggle
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const LedgerlyLogo(size: 40, showText: true),
                    const SunMoonToggle(),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      transform: Matrix4.translationValues(_shakeOffset, 0, 0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Main Liquid Glass Form Container
                          GlassCard(
                            borderRadius: 32,
                            padding: const EdgeInsets.all(28),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Header Title
                                  Text(
                                    _isSignUp ? 'Create Account' : 'Welcome Back',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _isSignUp
                                        ? 'Join Ledgerly Liquid Financial Engine'
                                        : 'Sign in to access your financial overview',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Sliding Segment Switcher
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.black26
                                          : const Color(0xFFE2E8F0),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              if (_isSignUp) {
                                                setState(() => _isSignUp = false);
                                              }
                                            },
                                            child: AnimatedContainer(
                                              duration:
                                                  const Duration(milliseconds: 250),
                                              padding: const EdgeInsets.symmetric(
                                                  vertical: 10),
                                              decoration: BoxDecoration(
                                                color: !_isSignUp
                                                    ? AppColors.emerald
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: !_isSignUp
                                                    ? [
                                                        BoxShadow(
                                                          color: AppColors.emerald
                                                              .withOpacity(0.35),
                                                          blurRadius: 8,
                                                          offset:
                                                              const Offset(0, 2),
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                              child: Text(
                                                'Sign In',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: !_isSignUp
                                                      ? Colors.white
                                                      : theme.colorScheme
                                                          .onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              if (!_isSignUp) {
                                                setState(() => _isSignUp = true);
                                              }
                                            },
                                            child: AnimatedContainer(
                                              duration:
                                                  const Duration(milliseconds: 250),
                                              padding: const EdgeInsets.symmetric(
                                                  vertical: 10),
                                              decoration: BoxDecoration(
                                                color: _isSignUp
                                                    ? AppColors.emerald
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: _isSignUp
                                                    ? [
                                                        BoxShadow(
                                                          color: AppColors.emerald
                                                              .withOpacity(0.35),
                                                          blurRadius: 8,
                                                          offset:
                                                              const Offset(0, 2),
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                              child: Text(
                                                'Create Account',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: _isSignUp
                                                      ? Colors.white
                                                      : theme.colorScheme
                                                          .onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Error Banner
                                  if (authProvider.errorMessage != null) ...[
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      margin: const EdgeInsets.only(bottom: 16),
                                      decoration: BoxDecoration(
                                        color: AppColors.rose.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.rose.withOpacity(0.4),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.error_outline_rounded,
                                              color: AppColors.rose, size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              authProvider.errorMessage!,
                                              style: const TextStyle(
                                                color: AppColors.rose,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],

                                  // Username Field
                                  TextFormField(
                                    controller: _usernameCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Username',
                                      prefixIcon:
                                          Icon(Icons.person_outline_rounded),
                                    ),
                                    validator: (val) =>
                                        (val == null || val.trim().isEmpty)
                                            ? 'Enter your username'
                                            : null,
                                  ),
                                  const SizedBox(height: 16),

                                  // Accordion Expansion for Email (Sign Up)
                                  AnimatedCrossFade(
                                    duration: const Duration(milliseconds: 300),
                                    crossFadeState: _isSignUp
                                        ? CrossFadeState.showFirst
                                        : CrossFadeState.showSecond,
                                    firstChild: Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: TextFormField(
                                        controller: _emailCtrl,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        decoration: const InputDecoration(
                                          labelText: 'Email Address',
                                          prefixIcon: Icon(Icons.email_outlined),
                                        ),
                                        validator: (val) {
                                          if (_isSignUp &&
                                              (val == null ||
                                                  !val.contains('@'))) {
                                            return 'Enter a valid email';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    secondChild: const SizedBox.shrink(),
                                  ),

                                  // Password Field
                                  TextFormField(
                                    controller: _passwordCtrl,
                                    obscureText: _obscurePassword,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      prefixIcon:
                                          const Icon(Icons.lock_outline_rounded),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                        onPressed: () => setState(() =>
                                            _obscurePassword = !_obscurePassword),
                                      ),
                                    ),
                                    validator: (val) {
                                      if (val == null || val.length < 6) {
                                        return 'Password must be at least 6 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),

                                  // Security Password Checklist
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 4),
                                    child: Row(
                                      children: [
                                        _CheckItem(
                                          label: '8+ chars',
                                          checked: _hasMinLength,
                                        ),
                                        const SizedBox(width: 16),
                                        _CheckItem(
                                          label: 'Letters included',
                                          checked: _hasNonNumeric,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Action Button
                                  SizedBox(
                                    height: 52,
                                    child: FilledButton(
                                      onPressed:
                                          authProvider.isLoading ? null : _submit,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.emerald,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        elevation: 4,
                                      ),
                                      child: authProvider.isLoading
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  _isSignUp
                                                      ? 'Create Account'
                                                      : 'Sign In',
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate().fade().scale(duration: 400.ms),
                          const SizedBox(height: 28),

                          // Engineering Attribution Badge
                          GlassCard(
                            borderRadius: 20,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Text(
                              'Ledgerly — Financial Engine • Built by Vivek Aajara',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  final String label;
  final bool checked;

  const _CheckItem({required this.label, required this.checked});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          checked
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: checked ? AppColors.emerald : Colors.grey,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: checked ? AppColors.emerald : Colors.grey,
            fontWeight: checked ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
