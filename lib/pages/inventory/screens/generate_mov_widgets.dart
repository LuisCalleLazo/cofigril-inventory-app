import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Widget auxiliar: Dropdown + botón "+" al lado
// ─────────────────────────────────────────────────────────────────────────────
class DropdownWithAction extends StatelessWidget {
  final Widget child;
  final String tooltip;
  final VoidCallback onAction;
  final bool enabled;

  const DropdownWithAction({
    super.key,
    required this.child,
    required this.tooltip,
    required this.onAction,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(child: child),
        const SizedBox(width: 4),
        SizedBox(
          width: 32,
          height: 32,
          child: Tooltip(
            message: tooltip,
            child: IconButton.filledTonal(
              style: IconButton.styleFrom(
                minimumSize: const Size(32, 32),
                padding: EdgeInsets.zero,
                backgroundColor: enabled
                    ? cs.secondaryContainer
                    : cs.surfaceContainerHighest,
              ),
              icon: Icon(
                Icons.add,
                size: 16,
                color: enabled ? cs.onSecondaryContainer : cs.outlineVariant,
              ),
              onPressed: enabled ? onAction : null,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget auxiliar: tarjeta con título de sección
// ─────────────────────────────────────────────────────────────────────────────
class SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const SectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header de sección
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHigh,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(
                bottom: BorderSide(color: cs.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                if (trailing != null) ...[
                  const Spacer(),
                  trailing!,
                ],
              ],
            ),
          ),
          // Contenido
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}
