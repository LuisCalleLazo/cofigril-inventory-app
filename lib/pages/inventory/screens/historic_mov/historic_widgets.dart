import 'package:cofigril_app/models/inventory/historic_movement_model.dart';
import 'package:cofigril_app/tokens/app_radius.dart';
import 'package:cofigril_app/tokens/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Qué ocurrió con el movimiento en una versión del histórico.
enum HistoricEvent {
  created('Creado', Icons.add_circle_outline),
  updated('Editado', Icons.edit_outlined),
  deleted('Eliminado', Icons.delete_outline);

  final String verb;
  final IconData icon;

  const HistoricEvent(this.verb, this.icon);

  Color color(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return switch (this) {
      HistoricEvent.created =>
        dark ? const Color(0xFF4ADE80) : const Color(0xFF15803D),
      HistoricEvent.updated =>
        dark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
      HistoricEvent.deleted => Theme.of(context).colorScheme.error,
    };
  }
}

/// Una versión del movimiento, numerada por orden cronológico.
class HistoricVersion {
  final HistoricMovementModel data;
  final int number;

  const HistoricVersion({required this.data, required this.number});

  /// Ordena los históricos desde la creación hasta la eliminación y los numera.
  static List<HistoricVersion> fromHistorics(List<HistoricMovementModel> list) {
    final versions = [
      for (final (index, data) in list.indexed)
        HistoricVersion(data: data, number: index),
    ];
    // A igualdad de fecha se respeta el orden de la API
    versions.sort((a, b) {
      final byDate = a._sortDate.compareTo(b._sortDate);
      return byDate != 0 ? byDate : a.number.compareTo(b.number);
    });
    return [
      for (final (index, version) in versions.indexed)
        HistoricVersion(data: version.data, number: index + 1),
    ];
  }

  HistoricEvent get event => _hasText(data.deletedAt)
      ? HistoricEvent.deleted
      : _hasText(data.updatedAt)
      ? HistoricEvent.updated
      : HistoricEvent.created;

  String? get date => switch (event) {
    HistoricEvent.deleted => data.deletedAt,
    HistoricEvent.updated => data.updatedAt,
    HistoricEvent.created => data.createdAt,
  };

  String get user =>
      switch (event) {
        HistoricEvent.deleted => data.deletedUser,
        HistoricEvent.updated => data.updatedUser,
        HistoricEvent.created => data.createdUser,
      } ??
      '';

  DateTime get _sortDate =>
      DateTime.tryParse(date ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);

  static bool _hasText(String? value) => value != null && value.isNotEmpty;
}

String formatHistoricDateTime(String? value) {
  if (value == null || value.isEmpty) return '—';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  return DateFormat('dd/MM/yyyy HH:mm').format(date.toLocal());
}

/// Centra el contenido y limita su ancho en pantallas grandes.
class HistoricPage extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final List<Widget> children;

  const HistoricPage({
    super.key,
    required this.onRefresh,
    required this.children,
  });

  static const double _maxWidth = 1280;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final margin = constraints.maxWidth < 600
            ? AppSpacing.md
            : AppSpacing.lg;
        final side = ((constraints.maxWidth - _maxWidth) / 2).clamp(
          margin,
          double.infinity,
        );
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(side, margin, side, AppSpacing.xl),
            children: children,
          ),
        );
      },
    );
  }
}

/// Tarjeta base de los históricos, con título opcional.
class HistoricCard extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;

  const HistoricCard({
    super.key,
    this.title,
    this.icon,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Icon(icon, size: 20, color: cs.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      title!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: AppSpacing.base),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Etiqueta redondeada, de un solo color.
class HistoricPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? color;

  const HistoricPill({super.key, required this.label, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: AppRadius.badgeRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: tint),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: tint,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dato de solo lectura: ícono, etiqueta y valor.
class HistoricInfo {
  final IconData icon;
  final String label;
  final String value;

  const HistoricInfo(this.icon, this.label, this.value);
}

/// Reparte los datos en tantas columnas como permita el ancho disponible.
class HistoricInfoGrid extends StatelessWidget {
  final List<HistoricInfo> items;
  final double minItemWidth;

  const HistoricInfoGrid({
    super.key,
    required this.items,
    this.minItemWidth = 220,
  });

  @override
  Widget build(BuildContext context) {
    return HistoricGrid(
      minItemWidth: minItemWidth,
      maxColumns: 4,
      children: [for (final item in items) _InfoTile(item)],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final HistoricInfo info;

  const _InfoTile(this.info);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final value = info.value.trim();
    final isEmpty = value.isEmpty || value == '—';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(info.icon, size: 18, color: cs.onSurfaceVariant),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              SelectableText(
                isEmpty ? 'Sin dato' : value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isEmpty ? FontWeight.w400 : FontWeight.w600,
                  color: isEmpty ? cs.onSurfaceVariant : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Cuadrícula de ancho fluido cuyas celdas toman el alto de su contenido.
class HistoricGrid extends StatelessWidget {
  final double minItemWidth;
  final int maxColumns;
  final List<Widget> children;

  const HistoricGrid({
    super.key,
    required this.minItemWidth,
    required this.maxColumns,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    const gap = AppSpacing.base;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + gap) / (minItemWidth + gap))
            .floor()
            .clamp(1, maxColumns);
        final width = ((constraints.maxWidth - gap * (columns - 1)) / columns)
            .floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Recuadro destacado para motivos y observaciones.
class HistoricNote extends StatelessWidget {
  final IconData icon;
  final String label;
  final String text;
  final Color color;

  const HistoricNote({
    super.key,
    required this.icon,
    required this.label,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(text, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mensaje a pantalla completa (error o lista vacía).
class HistoricMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  const HistoricMessage({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: onRetry == null ? cs.onSurfaceVariant : cs.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.base),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
