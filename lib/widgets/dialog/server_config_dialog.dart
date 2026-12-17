import 'package:cofigril_app/services/api_config.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

/// Permite cambiar el dominio de la API en este dispositivo.
class ServerConfigDialog extends StatefulWidget {
  const ServerConfigDialog({super.key});

  /// Abre el diálogo y avisa si se guardó. Retorna `true` si hubo un cambio.
  static Future<bool> show(BuildContext context) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => const ServerConfigDialog(),
    );
    if (changed != true) return false;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Servidor actualizado'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    return true;
  }

  @override
  State<ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends State<ServerConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  final _urlCtrl = TextEditingController(text: ApiConfig.baseUrl);
  bool _saving = false;

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _apply(Future<void> Function() change) async {
    setState(() => _saving = true);
    try {
      await change();
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('[ServerConfigDialog] $e');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la dirección')),
      );
    }
  }

  void _save() {
    if (_saving || !_formKey.currentState!.validate()) return;
    _apply(() => ApiConfig.save(_urlCtrl.text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CofiDialog(
      icon: Icons.dns_outlined,
      title: 'Configurar servidor',
      subtitle: 'Dirección de la API. Se guarda solo en este dispositivo.',
      maxWidth: 460,
      actions: [
        if (ApiConfig.isCustom)
          CofiDialogAction(
            text: 'Restablecer',
            onPressed: _saving ? null : () => _apply(ApiConfig.reset),
          ),
        CofiDialogAction(
          text: 'Cancelar',
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        ),
        CofiDialogAction(
          text: 'Guardar',
          isPrimary: true,
          isLoading: _saving,
          onPressed: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CofiTextInput(
              controller: _urlCtrl,
              labelText: 'Dominio o URL',
              hintText: 'midominio.com',
              prefixIcon: Icons.link,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              upperCase: false,
              autofocus: true,
              onSubmitted: (_) => _save(),
              validator: (v) => ApiConfig.normalize(v ?? '') == null
                  ? 'Ingresa un dominio o URL válida'
                  : null,
            ),
            const SizedBox(height: 12),
            Text(
              'Por defecto: ${ApiConfig.defaultUrl}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
