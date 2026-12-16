import 'package:expense_tracker/core/theme/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'paisio_card.dart';

class PaisioColorPickerSheet extends StatefulWidget {
  final Color initialColor;
  const PaisioColorPickerSheet({super.key, required this.initialColor});

  static Future<Color?> show(BuildContext context, Color currentColor) =>
      showModalBottomSheet<Color>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (_) => PaisioColorPickerSheet(initialColor: currentColor),
      );

  @override
  State<PaisioColorPickerSheet> createState() => _PickerState();
}

class _PickerState extends State<PaisioColorPickerSheet> {
  late HSVColor hsv = HSVColor.fromColor(widget.initialColor);
  late final hex = TextEditingController(text: _format(widget.initialColor));
  bool valid = true;

  String _format(Color c) =>
      c.toARGB32().toRadixString(16).substring(2).toUpperCase();

  void _update(HSVColor color) {
    setState(() {
      hsv = color;
      hex.text = _format(color.toColor());
      valid = true;
    });
  }

  void _parse(String value) {
    final digits = value.trim().replaceFirst(RegExp(r'^#'), '');
    setState(() {
      valid = RegExp(r'^[a-fA-F0-9]{6}$').hasMatch(digits);
      if (valid) {
        hsv = HSVColor.fromColor(Color(int.parse('FF$digits', radix: 16)));
      }
    });
  }

  @override
  void dispose() {
    hex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = hsv.toColor();
    final palette = AppTheme.palette(theme.brightness, color);
    Widget control(String label, double value, double max,
            ValueChanged<double> changed) =>
        Row(children: [
          SizedBox(width: 86, child: Text(label)),
          Expanded(
              child: Slider(
                  value: value,
                  max: max,
                  activeColor: palette.primary,
                  onChanged: changed)),
        ]);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: PaisioCard(
              margin: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text('Custom colour',
                              style: theme.textTheme.titleLarge)),
                      IconButton(
                          tooltip: 'Cancel',
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context)),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      CircleAvatar(backgroundColor: color, radius: 24),
                      const SizedBox(width: 16),
                      Expanded(
                          child: TextField(
                        controller: hex,
                        onChanged: _parse,
                        autocorrect: false,
                        decoration: InputDecoration(
                            labelText: 'Hex colour',
                            prefixText: '#',
                            errorText: valid ? null : 'Enter six hex digits'),
                      )),
                    ]),
                    const SizedBox(height: 16),
                    control(
                        'Hue', hsv.hue, 360, (v) => _update(hsv.withHue(v))),
                    control('Saturation', hsv.saturation, 1,
                        (v) => _update(hsv.withSaturation(v))),
                    control('Brightness', hsv.value, 1,
                        (v) => _update(hsv.withValue(v))),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: palette.onPrimary),
                      onPressed: valid
                          ? () {
                              HapticFeedback.selectionClick();
                              Navigator.pop(context, hsv.toColor());
                            }
                          : null,
                      child: const Text('Apply colour'),
                    ),
                  ]),
            ),
          )),
    );
  }
}
