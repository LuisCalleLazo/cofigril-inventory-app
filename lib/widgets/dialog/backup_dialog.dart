import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import 'package:cofigril_app/services/system_service.dart';

class BackupDialog extends StatefulWidget {
  const BackupDialog({super.key});

  @override
  State<BackupDialog> createState() => _BackupDialogState();
}

class _BackupDialogState extends State<BackupDialog> {
  final SystemService _systemService = SystemService();

  bool _loading = true;
  bool _saving = false;

  Uint8List? _backup;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    _generateBackup();
  }

  Future<void> _generateBackup() async {
    try {
      final response = await _systemService.getBackup();

      if (!mounted) return;

      setState(() {
        _backup = response.bytes;
        _fileName = response.fileName;
        _loading = false;
      });
    } catch (e) {
      debugPrint('ERROR BACKUP: $e');

      if (!mounted) return;

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al sacar backup: $e'),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  Future<void> _saveBackup() async {
    if (_backup == null || _fileName == null) return;

    try {
      setState(() {
        _saving = true;
      });

      final directory = await getDirectoryPath(
        confirmButtonText: 'Seleccionar carpeta',
      );

      if (directory == null) {
        if (!mounted) return;

        setState(() {
          _saving = false;
        });

        return;
      }

      final file = File('$directory/${_fileName!}');

      await file.writeAsBytes(_backup!);

      if (!mounted) return;

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup guardado correctamente')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el backup')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.backup_outlined),
          SizedBox(width: 10),
          Text('Sacar Backup'),
        ],
      ),

      content: SizedBox(width: 420, child: _buildContent()),

      actions: _buildActions(),
    );
  }

  Widget _buildContent() {
    // Mientras se genera el backup
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),

            SizedBox(height: 20),

            Text('Generando backup...', textAlign: TextAlign.center),

            SizedBox(height: 8),

            Text(
              'Espere un momento, esto puede tardar unos segundos.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Backup generado
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('El backup fue generado correctamente.'),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.insert_drive_file_outlined, size: 32),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _fileName ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      _formatSize(_backup!.length),
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildActions() {
    // Mientras genera el backup
    if (_loading) {
      return [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ];
    }

    // Cuando ya terminó de generar
    return [
      TextButton(
        onPressed: _saving ? null : () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),

      FilledButton.icon(
        onPressed: _saving ? null : _saveBackup,

        icon: _saving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.download_outlined),

        label: Text(_saving ? 'Guardando...' : 'Guardar backup'),
      ),
    ];
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
