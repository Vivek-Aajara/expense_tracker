import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/ambient_circle_background.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/sun_moon_toggle.dart';
import '../main_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController(text: 'vivek');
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
            child: const MainShell(),
          ),
        ),
      );
    } else if (mounted) {
      _triggerShakeAnimation();
    }
  }

  bool get _hasMinLength => _passwordCtrl.text.length >= 8;
  bool get _hasLetter => RegExp(r'[a-zA-Z]').hasMatch(_passwordCtrl.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();
    final isWide = MediaQuery.of(context).size.width >= 920;

    return Scaffold(
      body: AmbientCircleBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar with Logo & Theme Switcher (Matches Django UI top bar)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    LedgerlyLogo(size: 38, showText: true),
                    SunMoonToggle(),
                  ],
                ),
              ),

              // Main Responsive Body
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isWide ? 1040 : 460),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Left Column: Hero & Architectural Highlights (Matches Django dashboard.html)
                                Expanded(
                                  flex: 5,
                                  child: _buildHeroShowcase(theme, isDark),
                                ),
                                const SizedBox(width: 48),
                                // Right Column: Interactive Glass Auth Card
                                Expanded(
                                  flex: 5,
                                  child: _buildAuthCard(theme, isDark, authProvider),
                                ),
                              ],
                            )
                          : _buildAuthCard(theme, isDark, authProvider),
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

  // Left Showcase Column (Django Hero UI)
  Widget _buildHeroShowcase(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Brand Sub-Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.emerald.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.emerald.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.emerald,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Production Grade â€¢ Full-Stack API',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.emerald,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Main Headline
        Text(
          'Master your capital with crystal clarity.',
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 12),

        // Description
        Text(
          'A secure, user-isolated finance tracker built with Django REST Framework and high-performance reactive interfaces. Organise spending, observe trends, and hit monthly targets.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),

        // Feature 1
        _buildFeatureItem(
          icon: Icons.auto_graph_rounded,
          color: AppColors.emeraldGlow,
          title: 'Real-Time Aggregations',
          subtitle: 'Dynamic SQL group-by analytics with categorized expenditure ratios.',
          isDark: isDark,
        ),
        const SizedBox(height: 12),

        // Feature 2
        _buildFeatureItem(
          icon: Icons.shield_outlined,
          color: AppColors.cyan,
          title: 'Strict JWT Isolation',
          subtitle: 'Granular user-scoped permissions protecting personal transaction logs.',
          isDark: isDark,
        ),
        const SizedBox(height: 24),

        // Author Credit
        GlassCard(
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.emerald.withValues(alpha: 0.2),
                child: const Text(
                  'VA',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.emerald,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Engineered by Vivek Aajara',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    'Django REST Framework â€¢ JWT Auth â€¢ Flutter Neo-UI',
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1, end: 0);
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Interactive Auth Card (Replicates Django dashboard.html .auth-card)
  Widget _buildAuthCard(ThemeData theme, bool isDark, AuthProvider authProvider) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      transform: Matrix4.translationValues(_shakeOffset, 0, 0),
      child: GlassCard(
        borderRadius: 32,
        padding: const EdgeInsets.all(28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sliding Animated Auth Tabs (Matches Django #auth-tabs)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isSignUp = false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: !_isSignUp
                                ? (isDark ? const Color(0xFF1E293B) : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: !_isSignUp
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.login_rounded,
                                size: 16,
                                color: !_isSignUp ? AppColors.emerald : AppColors.mutedText,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Sign In',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: !_isSignUp ? theme.colorScheme.onSurface : AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isSignUp = true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _isSignUp
                                ? (isDark ? const Color(0xFF1E293B) : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _isSignUp
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_add_rounded,
                                size: 16,
                                color: _isSignUp ? AppColors.emerald : AppColors.mutedText,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Create Account',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _isSignUp ? theme.colorScheme.onSurface : AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Title and Subtitle
              Text(
                _isSignUp ? 'Create your account' : 'Welcome back',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isSignUp
                    ? 'Join Ledgerly\'s private financial engine.'
                    : 'Sign in to your private financial workspace.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),

              // Error Alert Box (if server rejected credentials or connection failed)
              if (authProvider.errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.rose.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.rose.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.rose, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          authProvider.errorMessage!,
                          style: const TextStyle(
                            color: AppColors.rose,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fade().shake(duration: 300.ms),

              // Expandable Email Field (Animated when switching between Sign In & Create Account)
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address (Optional)',
                      hintText: 'vivek@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                ),
                crossFadeState: _isSignUp ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
              ),

              // Username Field
              TextFormField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Username *',
                  hintText: 'e.g. vivek or VivekAajara',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Enter your username';
                  if (val.contains(' ')) return 'Username cannot contain spaces';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Password Field with Eye Toggle
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Password *',
                  hintText: 'At least 8 characters',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter your password';
                  if (_isSignUp && val.length < 8) return 'Password must be at least 8 characters';
                  return null;
                },
              ),

              // Security rules on registration
              if (_isSignUp) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    _CheckItem(label: '8+ chars', checked: _hasMinLength),
                    const SizedBox(width: 14),
                    _CheckItem(label: 'Letters included', checked: _hasLetter),
                  ],
                ),
              ],
              const SizedBox(height: 20),

              // Primary Glow Action Button (Sign In / Create Account)
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: authProvider.isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  child: authProvider.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isSignUp ? 'Create Account' : 'Sign In',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 18),

              // Quick fill demo pill
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.key_rounded, size: 14, color: AppColors.emerald),
                    label: const Text('Fill: vivek', style: TextStyle(fontSize: 11)),
                    onPressed: () {
                      setState(() {
                        _usernameCtrl.text = 'vivek';
                        _passwordCtrl.text = 'password123';
                      });
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.person_outline, size: 14, color: AppColors.cyan),
                    label: const Text('Fill: demo_user', style: TextStyle(fontSize: 11)),
                    onPressed: () {
                      setState(() {
                        _usernameCtrl.text = 'demo_user';
                        _passwordCtrl.text = 'password123';
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Switch Prompt
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isSignUp ? 'Already have an account?' : 'Don\'t have an account yet?',
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      _isSignUp ? 'Sign in' : 'Create one now',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.emerald,
                      ),
                    ),
                  ),
                ],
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
          checked ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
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
