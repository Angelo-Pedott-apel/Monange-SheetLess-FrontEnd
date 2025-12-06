import 'package:file_picker/file_picker.dart';

/// Pick a single CSV file on non-web platforms and return a map with
/// `bytes` (Uint8List) and `name` (String), or `null` if the user cancelled.
Future<Map<String, dynamic>?> pickFileCompat() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['csv'],
    withData: true,
  );

  if (result != null && result.files.single.bytes != null) {
    return {
      'bytes': result.files.single.bytes!,
      'name': result.files.single.name,
    };
  }

  return null;
}
