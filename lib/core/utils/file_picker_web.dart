import 'dart:async';
import 'dart:typed_data';
// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Web implementation: create an invisible file input and read the selected
/// file as an ArrayBuffer, returning a map with `bytes` and `name`.
Future<Map<String, dynamic>?> pickFileCompat() async {
  final input = html.FileUploadInputElement();
  input.accept = '.csv,text/csv';
  input.multiple = false;

  final completer = Completer<Map<String, dynamic>?>();

  input.onChange.listen((_) {
    final files = input.files;
    if (files == null || files.isEmpty) {
      completer.complete(null);
      return;
    }

    final file = files.first;
    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);

    reader.onLoad.listen((_) {
      final result = reader.result as Uint8List; // ✅ cast correto
      final bytes = result;
      completer.complete({'bytes': bytes, 'name': file.name});
    });

    reader.onError.listen((err) {
      completer.completeError(err);
    });
  });

  // Trigger the native file picker
  input.click();

  return completer.future;
}
