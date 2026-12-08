import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'bouncy_tap.dart';
import 'glass_card.dart';

/// Interactive Frosted Glass Color Picker Sheet with Live UI Component Preview Card,
/// 12 Fintech Preset Swatches, and Hue/Saturation/Value Sliders.
class PaisioColorPickerSheet extends StatefulWidget {
  final Color initialColor;
  final ValueChanged<Color> onColorChanged;

  const PaisioColorPickerSheet({
    super.key,
    required this.initialColor,
    required this.onColorChanged,
  });

  static Future<Color?> show(
      BuildContext context, Color currentColor) async {
    HapticFeedback.selectionClick();
    Color tempColor = currentColor;

    final result = await showModalBottomSheet<Color>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PaisioColorPickerSheet(
        initialColor: currentColor,
        onColorChanged: (c) => tempColor = c,
      ),
    );

    return result ?? tempColor;
  }

  @override
  State<PaisioColorPickerSheet> createState() => _PaisioColorPickerSheetState();
}

class _PaisioColorPickerSheetState extends State<PaisioColorPickerSheet> {
  late HSVColor _hsvColor;
  late TextEditingController _hexCtrl;

  static const List<(String, Color)> _presetSwatches = [
    ('Cyan', Color(0xFF0284C7)),
    ('Indigo', Color(0xFF4F46E5)),
    ('Emerald', Color(0xFF059669)),
    ('Amber', Color(0xFFD97706)),
    ('Rose', Color(0xFFE11D48)),
    ('Violet', Color(0xFF7C3AED)),
    ('Teal', Color(0xFF0D9488)),
    ('Lime', Color(0xFF65A30D)),
    ('Pink', Color(0xFFDB2777)),
    ('Orange', Color(0xFFEA580C)),
    ('Purple', Color(0xFF9333EA)),
    ('Sky', Color(0xFF0EA5E9)),
  ];

  @override
  void initState() {
    super.initState();
    _hsvColor = HSVColor.fromColor(widget.initialColor);
    _hexCtrl = TextEditingController(
        text:
            '#${widget.initialColor.value.toRadixString(16).substring(2).toUpperCase()}');
  }

  @override
  void dispose() {
    _hexCtrl.dispose();
    super.dispose();
  }

  void _updateColor(Color newColor) {
    setState(() {
      _hsvColor = HSVColor.fromColor(newColor);
      _hexCtrl.text =
          '#${newColor.value.toRadixString(16).substring(2).toUpperCase()}';
    });
    widget.onColorChanged(newColor);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = _hsvColor.toColor();
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.88;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: GlassCard(
            enableBlur: true,
            blurSigma: 20,
            borderRadius: 28,
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            color: isDark
                ? const Color(0xFF0C1224).withValues(alpha: 0.94)
                : Colors.white.withValues(alpha: 0.96),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle Bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black26,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Title Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: activeColor.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.color_lens_rounded,
                              color: activeColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Interactive Color Studio',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Personalize theme accents & button colors',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Live UI Component Preview Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: activeColor.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.20),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'LIVE UI PREVIEW',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: activeColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _hexCtrl.text,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: activeColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: activeColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Primary Button',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: activeColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: activeColor.withValues(alpha: 0.40),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle_rounded,
                                      size: 16, color: activeColor),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Active Pill',
                                    style: TextStyle(
                                      color: activeColor,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Preset Palette Grid (12 Swatches)
                  Text(
                    'FINTECH PRESET PALETTES',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _presetSwatches.map((preset) {
                      final isSelected =
                          activeColor.value == preset.$2.value;

                      return BouncyTap(
                        enableHaptic: true,
                        onTap: () => _updateColor(preset.$2),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? preset.$2.withValues(alpha: 0.22)
                                : (isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.black.withValues(alpha: 0.04)),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? preset.$2
                                  : Colors.transparent,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: preset.$2,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                preset.$1,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? (isDark ? Colors.white : AppColors.ink)
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Hue Rainbow Slider
                  Text(
                    'COLOR HUE SPECTRUM',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 18,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF0000),
                          Color(0xFFFFFF00),
                          Color(0xFF00FF00),
                          Color(0xFF00FFFF),
                          Color(0xFF0000FF),
                          Color(0xFFFF00FF),
                          Color(0xFFFF0000),
                        ],
                      ),
                    ),
                    child: SliderTheme(
                      data: SliderThemeData(
                        trackShape: const RectangularSliderTrackShape(),
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 10),
                        overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 16),
                        activeTrackColor: Colors.transparent,
                        inactiveTrackColor: Colors.transparent,
                        thumbColor: Colors.white,
                      ),
                      child: Slider(
                        value: _hsvColor.hue,
                        min: 0.0,
                        max: 360.0,
                        onChanged: (val) {
                          final newHSV = _hsvColor.withHue(val);
                          _updateColor(newHSV.toColor());
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Custom HEX Text Input Field
                  Text(
                    'HEX COLOR CODE',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _hexCtrl,
                    decoration: InputDecoration(
                      hintText: '#0284C7',
                      prefixIcon: Icon(Icons.tag_rounded, color: activeColor),
                    ),
                    onChanged: (val) {
                      final clean = val.replaceAll('#', '').trim();
                      if (clean.length == 6) {
                        final parsed = int.tryParse('FF$clean', radix: 16);
                        if (parsed != null) {
                          _hsvColor = HSVColor.fromColor(Color(parsed));
                          setState(() {});
                          widget.onColorChanged(Color(parsed));
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 20),

                  // Apply & Cancel Buttons
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: activeColor,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              Navigator.pop(context, activeColor);
                            },
                            child: const Text('Apply Color Theme',
                                style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
