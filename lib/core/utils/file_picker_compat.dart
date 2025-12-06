// Conditional export: on web use the html implementation, otherwise use the
// package:file_picker implementation.
export 'file_picker_io.dart' if (dart.library.html) 'file_picker_web.dart';
