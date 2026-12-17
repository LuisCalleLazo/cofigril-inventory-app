import 'package:cofigril_app/utils/upper_case_text_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ═══════════════════════════════════════════════════════════════
//  WIDGET PRINCIPAL
// ═══════════════════════════════════════════════════════════════

class CofiTextInput extends StatelessWidget {
  const CofiTextInput({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.width,
    this.contentPadding,
    this.borderRadius,
    this.filled = true,
    this.inputFormatters,
    this.upperCase = true,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onTap;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final double? width;
  final EdgeInsetsGeometry? contentPadding;
  final double? borderRadius;
  final bool filled;
  final List<TextInputFormatter>? inputFormatters;

  /// Convierte el texto a mayúsculas. Nunca se aplica a campos de contraseña
  /// (`obscureText: true`), que deben guardarse tal cual se escriben.
  final bool upperCase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final effectiveBorderRadius = borderRadius ?? 12;
    final effectivePadding =
        contentPadding ??
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14);

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(effectiveBorderRadius),
      borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(effectiveBorderRadius),
      borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(effectiveBorderRadius),
      borderSide: BorderSide(color: colorScheme.error, width: 1.2),
    );

    final inputWidget = TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: [
        if (upperCase && !obscureText) UpperCaseTextFormatter(),
        ...?inputFormatters,
      ],
      style: theme.textTheme.bodyLarge?.copyWith(
        color: enabled ? colorScheme.onSurface : theme.disabledColor,
      ),
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        labelStyle: theme.textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        floatingLabelStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
        errorStyle: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.error,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 20, color: colorScheme.onSurfaceVariant)
            : null,
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, size: 20, color: colorScheme.onSurfaceVariant)
            : null,
        suffix: suffix,
        filled: filled,
        fillColor: enabled
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
            : colorScheme.onSurface.withValues(alpha: 0.04),
        contentPadding: effectivePadding,
        border: border,
        enabledBorder: border,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        disabledBorder: border.copyWith(
          borderSide: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.08),
          ),
        ),
        counterText: maxLength != null ? null : '',
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: inputWidget);
    }

    return inputWidget;
  }
}
