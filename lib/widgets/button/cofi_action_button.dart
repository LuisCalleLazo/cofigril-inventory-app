import 'package:flutter/material.dart';

class CofiActionButton extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;
  final double? elevation;
  final double? borderRadius;

  const CofiActionButton({
    super.key,
    this.text,
    this.icon,
    this.onPressed,
    this.width,
    this.height,
    this.padding,
    this.alignment,
    this.elevation,
    this.borderRadius,
  }) : assert(
         text != null || icon != null,
         'Debes proporcionar al menos texto o un icono',
       );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final effectivePadding =
        padding ??
        EdgeInsets.symmetric(horizontal: text != null ? 24 : 16, vertical: 18);

    final effectiveBorderRadius = borderRadius ?? 12;

    Widget buttonContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: 20,
            color: onPressed == null
                ? theme.disabledColor
                : colorScheme.onPrimary,
          ),
          if (text != null) const SizedBox(width: 10),
        ],
        if (text != null)
          Text(
            text!,
            style: theme.textTheme.labelLarge?.copyWith(
              color: onPressed == null
                  ? theme.disabledColor
                  : colorScheme.onPrimary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
      ],
    );

    if (width != null || height != null || alignment != null) {
      buttonContent = SizedBox(
        width: width,
        height: height,
        child: Align(
          alignment: alignment ?? Alignment.center,
          child: buttonContent,
        ),
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: elevation ?? 0,
        padding: effectivePadding,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        disabledBackgroundColor: colorScheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: theme.disabledColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(effectiveBorderRadius),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: const Size(40, 40),
      ),
      child: buttonContent,
    );
  }
}
