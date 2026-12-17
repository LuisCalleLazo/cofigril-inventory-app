import 'package:cofigril_app/models/dashboard_model.dart';
import 'package:cofigril_app/utils/color_from_hex.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final _money = NumberFormat('#,##0.00', 'es_BO');
final _compact = NumberFormat.compact(locale: 'es');

/// Paleta categórica validada (orden fijo, nunca rotado). Los valores de
/// modo oscuro son los mismos tonos ajustados para fondo oscuro.
class ChartPalette {
  ChartPalette._();

  static const _light = [
    Color(0xFF257DE0), // azul
    Color(0xFFF47230), // naranja
    Color(0xFF00B894), // aqua
    Color(0xFFF2A600), // amarillo
    Color(0xFFEE7FAC), // magenta
    Color(0xFF008A17), // verde
  ];

  static const _dark = [
    Color(0xFF338CED),
    Color(0xFFE76624),
    Color(0xFF00A888),
    Color(0xFFD28E05),
    Color(0xFFE24D8B),
    Color(0xFF0AAC23),
  ];

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Color de la serie/porción por posición fija.
  static Color series(BuildContext context, int index) {
    final colors = _isDark(context) ? _dark : _light;
    return colors[index % colors.length];
  }

  /// Gris neutro para "OTROS".
  static Color other(BuildContext context) =>
      _isDark(context) ? const Color(0xFF6B6B6B) : const Color(0xFFB4B4B4);
}

/// Barra horizontal de un producto, pintada con su color.
class ProductBar extends StatelessWidget {
  /// 0..1
  final double ratio;

  /// Color guardado en el producto; si no tiene, se usa [fallback].
  final String? color;
  final Color fallback;

  const ProductBar({
    super.key,
    required this.ratio,
    required this.color,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final productColor = colorFromHex(color);
    return Container(
      height: 8,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        widthFactor: ratio.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: productColor ?? fallback,
            borderRadius: BorderRadius.circular(4),
            // Sin contorno, un blanco o un negro se perderían en el fondo
            border: productColor == null ? null : Border.all(color: cs.outline),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta contenedora con título y subtítulo.
class ChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  const ChartCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  final String message;
  const _EmptyChart(this.message);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 180,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded, color: cs.outline, size: 32),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Elemento de leyenda: muestra de color + texto en color de texto.
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  HISTOGRAMA: ventas e ingresos por periodo
// ═══════════════════════════════════════════════════════════════

class SalesHistogramChart extends StatelessWidget {
  final List<PeriodAmountModel> data;
  final String granularity;
  final bool showPurchases;

  const SalesHistogramChart({
    super.key,
    required this.data,
    required this.granularity,
    this.showPurchases = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final hasData = data.any((d) => d.sales > 0 || d.purchases > 0);
    if (!hasData) {
      return const _EmptyChart('Sin ventas ni ingresos en el periodo.');
    }

    final salesColor = ChartPalette.series(context, 0);
    final purchasesColor = ChartPalette.series(context, 1);

    final maxY = data.fold<double>(
      0,
      (m, d) => [
        m,
        d.sales,
        if (showPurchases) d.purchases,
      ].reduce((a, b) => a > b ? a : b),
    );

    final perGroup = showPurchases ? 2 : 1;
    // Mostrar como máximo ~10 etiquetas en el eje X
    final labelStep = (data.length / 10).ceil().clamp(1, data.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _LegendItem(color: salesColor, label: 'Ventas'),
            if (showPurchases)
              _LegendItem(color: purchasesColor, label: 'Ingresos (compras)'),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            // Ancho de barra según el espacio disponible por periodo
            final groupWidth = (constraints.maxWidth - 64) / data.length;
            final barWidth = ((groupWidth * 0.7 - 2) / perGroup).clamp(
              3.0,
              28.0,
            );
            return SizedBox(
              height: 280,
              child: BarChart(
                BarChartData(
                  maxY: maxY <= 0 ? 1 : maxY * 1.1,
                  alignment: BarChartAlignment.spaceAround,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: cs.outlineVariant.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 56,
                        getTitlesWidget: (value, meta) => SideTitleWidget(
                          meta: meta,
                          child: Text(
                            _compact.format(value),
                            maxLines: 1,
                            style: tt.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= data.length || i % labelStep != 0) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              data[i].label,
                              style: tt.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => cs.inverseSurface,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final period = data[group.x];
                        final isSales = rodIndex == 0;
                        return BarTooltipItem(
                          '${period.label}\n',
                          TextStyle(
                            color: cs.onInverseSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  '${isSales ? 'Ventas' : 'Ingresos'}: '
                                  'Bs ${_money.format(rod.toY)}',
                              style: TextStyle(
                                color: cs.onInverseSurface,
                                fontWeight: FontWeight.normal,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < data.length; i++)
                      BarChartGroupData(
                        x: i,
                        barsSpace: 2,
                        barRods: [
                          BarChartRodData(
                            toY: data[i].sales,
                            color: salesColor,
                            width: barWidth,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                          if (showPurchases)
                            BarChartRodData(
                              toY: data[i].purchases,
                              color: purchasesColor,
                              width: barWidth,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  PASTEL: participación (top 5 + OTROS)
// ═══════════════════════════════════════════════════════════════

class SharePieChart extends StatefulWidget {
  final List<ShareModel> data;
  final String emptyMessage;

  const SharePieChart({
    super.key,
    required this.data,
    this.emptyMessage = 'Sin datos en el periodo.',
  });

  @override
  State<SharePieChart> createState() => _SharePieChartState();
}

class _SharePieChartState extends State<SharePieChart> {
  int? _touched;

  Color _color(int index, ShareModel item) =>
      colorFromHex(item.color) ??
      (item.isOther
          ? ChartPalette.other(context)
          : ChartPalette.series(context, index));

  /// Texto oscuro sobre colores de producto claros; blanco en el resto.
  TextStyle _titleStyle(Color background, ShareModel item) {
    final dark =
        item.color != null &&
        ThemeData.estimateBrightnessForColor(background) == Brightness.light;
    return TextStyle(
      color: dark ? Colors.black87 : Colors.white,
      fontWeight: FontWeight.w700,
      fontSize: 12,
      shadows: dark
          ? null
          : const [Shadow(blurRadius: 2, color: Colors.black54)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final data = widget.data;

    if (data.isEmpty) return _EmptyChart(widget.emptyMessage);

    // Con colores de producto puede haber porciones del color del fondo
    final hasProductColors = data.any((d) => d.color != null);

    final pie = SizedBox(
      height: 200,
      width: 200,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 0,
          pieTouchData: PieTouchData(
            touchCallback: (event, response) {
              setState(() {
                _touched =
                    !event.isInterestedForInteractions ||
                        response?.touchedSection == null
                    ? null
                    : response!.touchedSection!.touchedSectionIndex;
              });
            },
          ),
          sections: [
            for (var i = 0; i < data.length; i++)
              PieChartSectionData(
                value: data[i].amount,
                color: _color(i, data[i]),
                radius: _touched == i ? 96 : 88,
                borderSide: hasProductColors
                    ? BorderSide(color: cs.outline)
                    : BorderSide(color: cs.surface, width: 2),
                // Porcentaje solo en porciones grandes (legible)
                title: data[i].share >= 0.06
                    ? '${(data[i].share * 100).toStringAsFixed(0)}%'
                    : '',
                titleStyle: _titleStyle(_color(i, data[i]), data[i]),
              ),
          ],
        ),
      ),
    );

    // Leyenda con nombre, monto y porcentaje (identidad nunca solo por color)
    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < data.length; i++)
          MouseRegion(
            onEnter: (_) => setState(() => _touched = i),
            onExit: (_) => setState(() => _touched = null),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
              decoration: BoxDecoration(
                color: _touched == i
                    ? cs.surfaceContainerHighest.withValues(alpha: 0.6)
                    : null,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _color(i, data[i]),
                      borderRadius: BorderRadius.circular(3),
                      border: data[i].color == null
                          ? null
                          : Border.all(color: cs.outline),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      data[i].label,
                      style: tt.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(data[i].share * 100).toStringAsFixed(1)}%',
                    style: tt.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 112,
                    child: Text(
                      'Bs ${_money.format(data[i].amount)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 520) {
          return Row(
            children: [
              pie,
              const SizedBox(width: 24),
              Expanded(child: legend),
            ],
          );
        }
        return Column(children: [pie, const SizedBox(height: 16), legend]);
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  PRODUCTOS MÁS VENDIDOS: lista con barra (nombre, barra, monto)
// ═══════════════════════════════════════════════════════════════

class TopProductsChart extends StatelessWidget {
  final List<ProductSalesModel> data;
  const TopProductsChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final qty = NumberFormat('#,##0.##', 'es_BO');

    if (data.isEmpty) {
      return const _EmptyChart('Sin productos vendidos en el periodo.');
    }

    final max = data.first.amount <= 0 ? 1.0 : data.first.amount;
    final barColor = ChartPalette.series(context, 0);

    return Column(
      children: [
        for (var i = 0; i < data.length; i++)
          Tooltip(
            message:
                '${data[i].product}\n'
                'Cantidad: ${qty.format(data[i].quantity)} ${data[i].unitMeasure}\n'
                'Monto: Bs ${_money.format(data[i].amount)}',
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text(
                          '${i + 1}.',
                          maxLines: 1,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          data[i].product,
                          style: tt.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Bs ${_money.format(data[i].amount)}',
                        style: tt.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const SizedBox(width: 26),
                      Expanded(
                        child: ProductBar(
                          ratio: data[i].amount / max,
                          color: data[i].color,
                          fallback: barColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${qty.format(data[i].quantity)} ${data[i].unitMeasure}',
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
