import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Campo "Rango de fechas" de los diálogos de reportes. Sin valor, todas.
class DateRangeField extends StatelessWidget {
  final DateTimeRange? dateRange;
  final ValueChanged<DateTimeRange?> onChanged;

  const DateRangeField({
    super.key,
    required this.dateRange,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dateRange = this.dateRange;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    String dateText = 'Todas las fechas';
    if (dateRange != null) {
      final start = DateFormat('dd/MM/yyyy').format(dateRange.start);
      final end = DateFormat('dd/MM/yyyy').format(dateRange.end);
      dateText = '$start - $end';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rango de fechas',
          style: theme.textTheme.labelMedium?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(now.year - 10),
              lastDate: DateTime(now.year + 2),
              initialDateRange: dateRange,
            );
            if (picked != null) onChanged(picked);
          },
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
              suffixIcon: dateRange != null
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => onChanged(null),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(dateText),
          ),
        ),
      ],
    );
  }
}
