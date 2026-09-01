import 'package:cofigril_app/models/business/transaction.dart';
import 'package:flutter/material.dart';

extension TransactionTypeUi on TransactionEnum {
  String get label {
    switch (this) {
      case TransactionEnum.openingBalance:
        return 'Saldo Inicial';
      case TransactionEnum.sale:
        return 'Venta';
      case TransactionEnum.purchase:
        return 'Compra';
      case TransactionEnum.customerReceipt:
        return 'Cobro a Cliente';
      case TransactionEnum.supplierPayment:
        return 'Pago a Proveedor';
      case TransactionEnum.creditNote:
        return 'Nota de Crédito';
      case TransactionEnum.debitNote:
        return 'Nota de Débito';
      case TransactionEnum.adjustment:
        return 'Ajuste';
      case TransactionEnum.refund:
        return 'Reembolso';
    }
  }

  /// true si el movimiento reduce la deuda (abono/pago/nota de crédito/reembolso)
  bool get isCredit {
    switch (this) {
      case TransactionEnum.customerReceipt:
      case TransactionEnum.supplierPayment:
      case TransactionEnum.creditNote:
      case TransactionEnum.refund:
        return true;
      case TransactionEnum.openingBalance:
      case TransactionEnum.sale:
      case TransactionEnum.purchase:
      case TransactionEnum.debitNote:
      case TransactionEnum.adjustment:
        return false;
    }
  }

  Color get color {
    return isCredit ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
  }

  IconData get icon {
    switch (this) {
      case TransactionEnum.openingBalance:
        return Icons.flag_outlined;
      case TransactionEnum.sale:
        return Icons.point_of_sale;
      case TransactionEnum.purchase:
        return Icons.shopping_cart_outlined;
      case TransactionEnum.customerReceipt:
        return Icons.payments_outlined;
      case TransactionEnum.supplierPayment:
        return Icons.outbox_outlined;
      case TransactionEnum.creditNote:
        return Icons.arrow_downward;
      case TransactionEnum.debitNote:
        return Icons.arrow_upward;
      case TransactionEnum.adjustment:
        return Icons.tune;
      case TransactionEnum.refund:
        return Icons.replay;
    }
  }
}
