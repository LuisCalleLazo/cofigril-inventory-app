import 'package:cofigril_app/models/business/account_status.dart';
import 'package:cofigril_app/utils/currency_formatter.dart';
import 'package:cofigril_app/widgets/business/account_status_badge.dart';
import 'package:flutter/material.dart';

/// Card de resumen para una cuenta por cobrar (cliente) o por pagar
/// (proveedor). Es agnóstico al tipo de cuenta: recibe los valores ya
/// resueltos, así se reutiliza en ambas pantallas.
class AccountSummaryCard extends StatelessWidget {
  final String accountHolderName;
  final String accountHolderLabel; // "Cliente" o "Proveedor"
  final double currentBalance;
  final String balanceLabel; // "Saldo por Cobrar" o "Saldo por Pagar"
  final AccountStatus status;

  /// Solo aplica a cuentas de clientes. Si es null, la fila no se muestra.
  final double? creditLimit;

  /// Puede no venir en el modelo (p. ej. SupplierAccountModel no lo trae).
  final DateTime? lastMovementDate;

  const AccountSummaryCard({
    super.key,
    required this.accountHolderName,
    required this.accountHolderLabel,
    required this.currentBalance,
    required this.balanceLabel,
    required this.status,
    this.creditLimit,
    this.lastMovementDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isOverLimit =
        creditLimit != null &&
        creditLimit! > 0 &&
        currentBalance > creditLimit!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 560;
        return Card(
          elevation: 0,
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: EdgeInsets.all(isNarrow ? 16 : 20),
            child: Builder(
              builder: (context) {
                final header = Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text(
                        accountHolderName.isNotEmpty
                            ? accountHolderName[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            accountHolderLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            accountHolderName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: isNarrow ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (isNarrow) ...[
                            const SizedBox(height: 6),
                            AccountStatusBadge(status: status, compact: true),
                          ],
                        ],
                      ),
                    ),
                    if (!isNarrow) AccountStatusBadge(status: status),
                  ],
                );

                final metrics = Wrap(
                  spacing: 32,
                  runSpacing: 16,
                  children: [
                    _MetricTile(
                      label: balanceLabel,
                      value: CurrencyFormatter.format(currentBalance),
                      valueColor: isOverLimit ? colorScheme.error : null,
                      emphasize: true,
                    ),
                    // if (creditLimit != null)
                    //   _MetricTile(
                    //     label: 'Límite de Crédito',
                    //     value: CurrencyFormatter.format(creditLimit!),
                    //   ),

                    // if (creditLimit != null)
                    //   _MetricTile(
                    //     label: 'Disponible',
                    //     value: CurrencyFormatter.format(
                    //       (creditLimit! - currentBalance).clamp(
                    //         double.negativeInfinity,
                    //         creditLimit!,
                    //       ),
                    //     ),
                    //     valueColor: isOverLimit ? colorScheme.error : null,
                    //   ),
                    if (lastMovementDate != null)
                      _MetricTile(
                        label: 'Último Movimiento',
                        value: _formatDate(lastMovementDate!),
                      ),
                  ],
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    header,
                    SizedBox(height: isNarrow ? 14 : 20),
                    Divider(color: colorScheme.outlineVariant, height: 1),
                    SizedBox(height: isNarrow ? 14 : 20),
                    metrics,
                    if (isOverLimit) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 18,
                              color: colorScheme.onErrorContainer,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'El saldo actual supera el límite de crédito asignado.',
                                style: TextStyle(
                                  color: colorScheme.onErrorContainer,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  const _MetricTile({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style:
                (emphasize
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.titleMedium)
                    ?.copyWith(fontWeight: FontWeight.bold, color: valueColor),
          ),
        ],
      ),
    );
  }
}
