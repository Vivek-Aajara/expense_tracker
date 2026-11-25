import 'dart:ui';
import 'package:flutter/material.dart';

class LedgerlyLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const LedgerlyLogo({
    super.key,
    this.size = 56.0,
    this.showText = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final logoIcon = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF10B981),
                  const Color(0xFF06B6D4),
                  const Color(0xFF6366F1),
                ]
              : [
                  const Color(0xFF059669),
                  const Color(0xFF0284C7),
                  const Color(0xFF4F46E5),
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 1.5,
              ),
              color: Colors.white.withOpacity(0.12),
            ),
            child: Center(
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: size * 0.52,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );

    if (!showText) return logoIcon;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logoIcon,
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Ledgerly',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                fontSize: size * 0.42,
              ),
            ),
            Text(
              'LIQUID FINANCIAL ENGINE',
              style: TextStyle(
                fontSize: size * 0.18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: const Color(0xFF10B981),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
