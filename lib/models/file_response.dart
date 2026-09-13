import 'dart:typed_data';

class FileResponse {
  final Uint8List bytes;
  final String fileName;

  const FileResponse({required this.bytes, required this.fileName});
}
