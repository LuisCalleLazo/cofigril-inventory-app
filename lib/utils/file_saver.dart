import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// Guarda un archivo generado: en escritorio pregunta dónde, en la web lo
/// descarga y en el celular abre el menú para guardarlo o compartirlo.
///
/// Devuelve el mensaje para el usuario, o null si canceló.
Future<String?> saveFile({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  final file = XFile.fromData(bytes, name: fileName, mimeType: mimeType);

  if (kIsWeb) {
    await file.saveTo(fileName);
    return 'Archivo descargado: $fileName';
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android || TargetPlatform.iOS:
      final result = await SharePlus.instance.share(
        ShareParams(files: [file], fileNameOverrides: [fileName]),
      );
      return result.status == ShareResultStatus.dismissed
          ? null
          : 'Archivo listo: $fileName';
    default:
      final dot = fileName.lastIndexOf('.');
      final extension = dot < 0 ? '' : fileName.substring(dot);
      final location = await getSaveLocation(
        suggestedName: fileName,
        acceptedTypeGroups: [
          if (extension.isNotEmpty)
            XTypeGroup(
              label: extension.substring(1).toUpperCase(),
              extensions: [extension.substring(1)],
            ),
        ],
      );
      if (location == null) return null;

      // No todos los sistemas agregan la extensión al escribir otro nombre
      final path = location.path.toLowerCase().endsWith(extension.toLowerCase())
          ? location.path
          : '${location.path}$extension';
      await file.saveTo(path);
      return 'Guardado en $path';
  }
}
