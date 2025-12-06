import '../../models/import_preview.dart';
import 'api_service.dart';

class ImportService {
  /// Preview CSV for transactions
  static Future<ImportPreview> previewTransactionsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId,
  ) async {
    final response = await ApiService.uploadMultipart(
      '${ApiService.getBaseUrl()}/import/csv',
      'file',
      fileBytes,
      fileName,
      {'groupId': groupId},
    );
    return ImportPreview.fromJson(response);
  }

  /// Commit transactions CSV import
  static Future<ImportPreview> commitTransactionsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId, {
    bool allOrNothing = false,
  }) async {
    final response = await ApiService.uploadMultipart(
      '${ApiService.getBaseUrl()}/import/csv/commit',
      'file',
      fileBytes,
      fileName,
      {
        'groupId': groupId,
        'allOrNothing': allOrNothing.toString(),
      },
    );
    return ImportPreview.fromJson(response);
  }

  /// Preview CSV for categories
  static Future<ImportPreview> previewCategoriesCSV(
    List<int> fileBytes,
    String fileName,
    String groupId,
  ) async {
    final response = await ApiService.uploadMultipart(
      '${ApiService.getBaseUrl()}/import/categories/preview',
      'file',
      fileBytes,
      fileName,
      {'groupId': groupId},
    );
    return ImportPreview.fromJson(response);
  }

  /// Commit categories CSV import
  static Future<ImportPreview> commitCategoriesCSV(
    List<int> fileBytes,
    String fileName,
    String groupId, {
    bool allOrNothing = false,
  }) async {
    final response = await ApiService.uploadMultipart(
      '${ApiService.getBaseUrl()}/import/categories/commit',
      'file',
      fileBytes,
      fileName,
      {
        'groupId': groupId,
        'allOrNothing': allOrNothing.toString(),
      },
    );
    return ImportPreview.fromJson(response);
  }

  /// Preview CSV for payment methods
  static Future<ImportPreview> previewPaymentMethodsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId,
  ) async {
    final response = await ApiService.uploadMultipart(
      '${ApiService.getBaseUrl()}/import/payment-methods/preview',
      'file',
      fileBytes,
      fileName,
      {'groupId': groupId},
    );
    return ImportPreview.fromJson(response);
  }

  /// Commit payment methods CSV import
  static Future<ImportPreview> commitPaymentMethodsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId, {
    bool allOrNothing = false,
  }) async {
    final response = await ApiService.uploadMultipart(
      '${ApiService.getBaseUrl()}/import/payment-methods/commit',
      'file',
      fileBytes,
      fileName,
      {
        'groupId': groupId,
        'allOrNothing': allOrNothing.toString(),
      },
    );
    return ImportPreview.fromJson(response);
  }
}
