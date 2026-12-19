import 'package:flutter/material.dart';

/// Controles en una fila que baja de línea si no entran; con [stacked], uno
/// debajo del otro a todo el ancho.
class AccountControlsBar extends StatelessWidget {
  final bool stacked;
  final List<Widget> children;

  const AccountControlsBar({
    super.key,
    required this.stacked,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      );
    }
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: children,
    );
  }
}
