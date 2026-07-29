import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
//  WIDGET PRINCIPAL  (sin cambios respecto a la versión anterior)
// ═══════════════════════════════════════════════════════════════

class CofiColorInput extends FormField<Color> {
  CofiColorInput({
    super.key,
    super.initialValue,
    this.labelText,
    this.hintText,
    this.enabled = true,
    this.width,
    this.borderRadius,
    this.contentPadding,
    this.filled = true,
    this.onChanged,
    super.validator,
    super.autovalidateMode,
  }) : super(
         enabled: enabled,
         builder: (field) => (field as _CofiColorInputState)._build(),
       );

  final String? labelText;
  final String? hintText;
  final bool enabled;
  final double? width;
  final double? borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final bool filled;
  final ValueChanged<Color?>? onChanged;

  @override
  FormFieldState<Color> createState() => _CofiColorInputState();
}

class _CofiColorInputState extends FormFieldState<Color> {
  CofiColorInput get widget => super.widget as CofiColorInput;

  void _setColor(Color? color) {
    didChange(color);
    widget.onChanged?.call(color);
  }

  Future<void> _openPicker() async {
    final picked = await showDialog<Color>(
      context: context,
      builder: (_) => _ColorPickerDialog(initialColor: value ?? Colors.blue),
    );
    if (picked != null) _setColor(picked);
  }

  Widget _build() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveBorderRadius = widget.borderRadius ?? 12;
    final effectivePadding =
        widget.contentPadding ??
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14);
    final borderColor = errorText != null
        ? colorScheme.error
        : colorScheme.outline.withValues(alpha: 0.5);

    final content = InkWell(
      onTap: widget.enabled ? _openPicker : null,
      borderRadius: BorderRadius.circular(effectiveBorderRadius),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
          errorText: errorText,
          filled: widget.filled,
          fillColor: widget.enabled
              ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
              : colorScheme.onSurface.withValues(alpha: 0.04),
          contentPadding: effectivePadding,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(effectiveBorderRadius),
            borderSide: BorderSide(
              color: colorScheme.outline.withValues(alpha: 0.5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(effectiveBorderRadius),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(effectiveBorderRadius),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(effectiveBorderRadius),
            borderSide: BorderSide(color: colorScheme.error, width: 1.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ?? Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.5),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value != null
                    ? colorToHex(value!)
                    : (widget.hintText ?? 'Seleccionar color'),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: value != null
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
            Icon(
              Icons.palette_outlined,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );

    return widget.width != null
        ? SizedBox(width: widget.width, child: content)
        : content;
  }
}

// ═══════════════════════════════════════════════════════════════
//  DIALOG DE SELECCIÓN — escala HSV completa (estilo web)
// ═══════════════════════════════════════════════════════════════

class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({required this.initialColor});
  final Color initialColor;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initialColor);
  late final TextEditingController _hexController = TextEditingController(
    text: colorToHex(_hsv.toColor()),
  );

  static const double _svHeight = 160;

  void _updateHsv(HSVColor hsv) {
    setState(() {
      _hsv = hsv;
      _hexController.text = colorToHex(_hsv.toColor());
    });
  }

  void _onHexChanged(String text) {
    final parsed = colorFromHex(text);
    if (parsed != null) setState(() => _hsv = HSVColor.fromColor(parsed));
  }

  void _onPanSV(Offset local, Size size) {
    final s = (local.dx / size.width).clamp(0.0, 1.0);
    final v = 1 - (local.dy / size.height).clamp(0.0, 1.0);
    _updateHsv(_hsv.withSaturation(s).withValue(v));
  }

  void _onPanHue(double dx, double width) {
    final hue = (dx / width).clamp(0.0, 1.0) * 360;
    _updateHsv(_hsv.withHue(hue));
  }

  @override
  Widget build(BuildContext context) {
    final color = _hsv.toColor();
    final hueColor = HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor();

    return AlertDialog(
      title: const Text('Seleccionar color'),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Área de saturación / valor
            LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, _svHeight);
                return GestureDetector(
                  onPanDown: (d) => _onPanSV(d.localPosition, size),
                  onPanUpdate: (d) => _onPanSV(d.localPosition, size),
                  child: Container(
                    width: size.width,
                    height: size.height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(
                        colors: [Colors.white, hueColor],
                      ),
                    ),
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black],
                      ),
                    ),
                    child: Align(
                      alignment: Alignment(
                        _hsv.saturation * 2 - 1,
                        (1 - _hsv.value) * 2 - 1,
                      ),
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black38, blurRadius: 3),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // Slider de matiz (hue) — 0 a 360°
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                return GestureDetector(
                  onPanDown: (d) => _onPanHue(d.localPosition.dx, width),
                  onPanUpdate: (d) => _onPanHue(d.localPosition.dx, width),
                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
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
                    child: Align(
                      alignment: Alignment(_hsv.hue / 360 * 2 - 1, 0),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hueColor,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(color: Colors.black38, blurRadius: 3),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black26),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _hexController,
                    decoration: const InputDecoration(
                      labelText: 'Hex',
                      prefixText: '#',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: _onHexChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, color),
          child: const Text('Aceptar'),
        ),
      ],
    );
  }
}
