class ImportRowPreview {
  final int rowNumber;
  final String rawLine;
  final bool valid;
  final bool duplicate;
  final List<String> errors;
  final Map<String, dynamic> parsed;

  ImportRowPreview({
    required this.rowNumber,
    required this.rawLine,
    required this.valid,
    required this.duplicate,
    required this.errors,
    required this.parsed,
  });

  factory ImportRowPreview.fromJson(Map<String, dynamic> json) {
    return ImportRowPreview(
      rowNumber: json['rowNumber'] as int,
      rawLine: json['rawLine'] as String,
      valid: json['valid'] as bool,
      duplicate: json['duplicate'] as bool,
      errors: List<String>.from(json['errors'] as List? ?? []),
      parsed: json['parsed'] as Map<String, dynamic>? ?? {},
    );
  }
}

class ImportPreview {
  final String previewId;
  final String groupId;
  final String requestedBy;
  final String filename;
  final int totalRows;
  final int validRows;
  final int invalidRows;
  final int duplicateRows;
  final String createdAt;
  final List<ImportRowPreview> rows;

  ImportPreview({
    required this.previewId,
    required this.groupId,
    required this.requestedBy,
    required this.filename,
    required this.totalRows,
    required this.validRows,
    required this.invalidRows,
    required this.duplicateRows,
    required this.createdAt,
    required this.rows,
  });

  factory ImportPreview.fromJson(Map<String, dynamic> json) {
    return ImportPreview(
      previewId: json['previewId'] as String,
      groupId: json['groupId'] as String,
      requestedBy: json['requestedBy'] as String,
      filename: json['filename'] as String,
      totalRows: json['totalRows'] as int,
      validRows: json['validRows'] as int,
      invalidRows: json['invalidRows'] as int,
      duplicateRows: json['duplicateRows'] as int,
      createdAt: json['createdAt'] as String,
      rows: (json['rows'] as List?)
              ?.map((e) => ImportRowPreview.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
