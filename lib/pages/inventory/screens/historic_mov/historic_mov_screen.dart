import 'package:flutter/material.dart';

class HistoricMovScreen extends StatefulWidget {
  final int movementId;
  final int number;
  final String voucherType;
  const HistoricMovScreen({
    super.key,
    required this.movementId,
    required this.number,
    required this.voucherType,
  });

  @override
  State<HistoricMovScreen> createState() => _HistoricMovScreenState();
}

class _HistoricMovScreenState extends State<HistoricMovScreen> {
  @override
  Widget build(BuildContext context) {
    return Focus(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Historicos del movimiento Nro ${widget.number} - ${widget.voucherType}',
          ),
        ),
      ),
    );
  }
}
