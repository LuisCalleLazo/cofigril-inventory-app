import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
//  COFI DIALOG — Diálogo elegante con actions por defecto
// ═══════════════════════════════════════════════════════════════

class CofiDialog extends StatelessWidget {
  const CofiDialog({
    super.key,
    this.icon,
    this.title,
    this.subtitle,
    required this.child,
    this.actions,
    this.confirmText = 'Aceptar',
    this.cancelText = 'Cancelar',
    this.onConfirm,
    this.onCancel,
    this.confirmLoading = false,
    this.showActions = true,
    this.maxWidth = 400,
    this.borderRadius,
    this.elevation,
    this.insetPadding,
    this.backgroundColor,
    this.barrierDismissible = true,
    this.showCloseButton = false,
  });

  final IconData? icon;
  final String? title;
  final String? subtitle;
  final Widget child;

  /// Actions personalizados. Si es null, se generan los por defecto.
  final List<Widget>? actions;

  /// Texto del botón primario (por defecto: "Aceptar")
  final String confirmText;

  /// Texto del botón secundario (por defecto: "Cancelar")
  final String cancelText;

  /// Callback al presionar el botón primario. Si es null, solo cierra el diálogo.
  final VoidCallback? onConfirm;

  /// Callback al presionar cancelar. Si es null, solo cierra el diálogo.
  final VoidCallback? onCancel;

  final bool confirmLoading;

  /// Si es false, no se muestran actions (ni los por defecto ni los custom)
  final bool showActions;

  final double maxWidth;
  final double? borderRadius;
  final double? elevation;
  final EdgeInsets? insetPadding;
  final Color? backgroundColor;
  final bool barrierDismissible;
  final bool showCloseButton;

  // ── Helpers estáticos ────────────────────────────────────────

  static Future<bool> confirm(
    BuildContext context, {
    IconData? icon,
    String? title,
    String? subtitle,
    String? confirmText,
    String? cancelText,
    bool isDestructive = false,
  }) async {
    final result = await show<bool>(
      context,
      icon: icon,
      title: title ?? '¿Estás seguro?',
      subtitle: subtitle,
      confirmText: confirmText ?? 'Confirmar',
      cancelText: cancelText ?? 'Cancelar',
      onConfirm: (ctx) => Navigator.of(ctx).pop(true),
      onCancel: (ctx) => Navigator.of(ctx).pop(false),
    );
    return result ?? false;
  }

  static Future<bool> confirmAsync(
    BuildContext context, {
    IconData? icon,
    String? title,
    String? subtitle,
    String confirmText = 'Confirmar',
    String cancelText = 'Cancelar',
    required Future<void> Function() onConfirm,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        var isLoading = false;
        String? errorMessage;

        return StatefulBuilder(
          builder: (context, setState) => PopScope(
            canPop: !isLoading,
            child: CofiDialog(
              icon: icon,
              title: title ?? '¿Estás seguro?',
              subtitle: subtitle,
              confirmText: isLoading ? 'Procesando...' : confirmText,
              cancelText: cancelText,
              confirmLoading: isLoading,
              showCloseButton: !isLoading,
              onCancel: isLoading
                  ? null
                  : () => Navigator.of(dialogContext).pop(false),
              onConfirm: isLoading
                  ? null
                  : () async {
                      setState(() {
                        isLoading = true;
                        errorMessage = null;
                      });
                      try {
                        await onConfirm();
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      } catch (error) {
                        if (dialogContext.mounted) {
                          setState(() {
                            isLoading = false;
                            errorMessage = error.toString();
                          });
                        }
                      }
                    },
              child: errorMessage == null
                  ? const SizedBox.shrink()
                  : Text(
                      errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
            ),
          ),
        );
      },
    );
    return result ?? false;
  }

  static Future<void> info(
    BuildContext context, {
    IconData? icon,
    String? title,
    String? subtitle,
    String? buttonText,
    Widget? child,
  }) async {
    await show<void>(
      context,
      icon: icon ?? Icons.info_outline,
      title: title ?? 'Información',
      subtitle: subtitle,
      confirmText: buttonText ?? 'Entendido',
      cancelText: '', // Oculta cancelar
      child: child,
    );
  }

  static Future<T?> show<T>(
    BuildContext context, {
    IconData? icon,
    String? title,
    String? subtitle,
    Widget? child,
    String confirmText = 'Aceptar',
    String cancelText = 'Cancelar',
    void Function(BuildContext dialogContext)? onConfirm,
    void Function(BuildContext dialogContext)? onCancel,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => CofiDialog(
        icon: icon,
        title: title,
        subtitle: subtitle,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: () {
          if (onConfirm != null) {
            onConfirm(ctx);
          } else {
            Navigator.of(ctx).pop();
          }
        },
        onCancel: () {
          if (onCancel != null) {
            onCancel(ctx);
          } else {
            Navigator.of(ctx).pop();
          }
        },
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────

  List<Widget> _buildDefaultActions(BuildContext context) {
    final List<Widget> result = [];

    if (cancelText.isNotEmpty) {
      result.add(CofiDialogAction(text: cancelText, onPressed: onCancel));
    }

    result.add(
      CofiDialogAction(
        text: confirmText,
        isPrimary: true,
        isLoading: confirmLoading,
        onPressed: onConfirm,
      ),
    );

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final effectiveRadius = borderRadius ?? 20;
    final effectiveElevation = elevation ?? 0;

    final effectiveActions = actions ?? _buildDefaultActions(context);

    return Dialog(
      insetPadding:
          insetPadding ??
          const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      backgroundColor: backgroundColor ?? colorScheme.surface,
      elevation: effectiveElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(effectiveRadius),
        side: effectiveElevation == 0
            ? BorderSide(
                color: colorScheme.outline.withValues(alpha: 0.2),
                width: 1,
              )
            : BorderSide.none,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showCloseButton)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          size: 20,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(32, 32),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  if (icon != null) ...[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withValues(
                          alpha: 0.6,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 24, color: colorScheme.primary),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (title != null)
                    Text(
                      title!,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                        height: 1.2,
                      ),
                    ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── Divider sutil ───────────────────────────────────
            if (title != null || subtitle != null || icon != null) ...[
              const SizedBox(height: 20),
              Divider(
                height: 1,
                color: colorScheme.outline.withValues(alpha: 0.15),
                indent: 24,
                endIndent: 24,
              ),
            ],

            // ── Body ───────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: DefaultTextStyle(
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                  child: child,
                ),
              ),
            ),

            // ── Actions ────────────────────────────────────────
            if (showActions && effectiveActions.isNotEmpty) ...[
              Divider(
                height: 1,
                color: colorScheme.outline.withValues(alpha: 0.15),
                indent: 24,
                endIndent: 24,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: effectiveActions,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  COFI DIALOG ACTION
// ═══════════════════════════════════════════════════════════════

class CofiDialogAction extends StatelessWidget {
  const CofiDialogAction({
    super.key,
    required this.text,
    this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isDestructive;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (isPrimary) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: isDestructive
              ? colorScheme.error
              : colorScheme.primary,
          foregroundColor: isDestructive
              ? colorScheme.onError
              : colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          minimumSize: const Size(0, 40),
        ),
        child: isLoading
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: isDestructive
                          ? colorScheme.onError
                          : colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    text,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              )
            : Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      );
    }

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isDestructive
            ? colorScheme.error
            : colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: const Size(0, 40),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}
