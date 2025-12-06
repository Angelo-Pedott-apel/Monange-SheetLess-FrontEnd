import 'package:flutter/material.dart';
import '../models/import_preview.dart';
import '../core/services/import_service.dart';

class ImportProvider extends ChangeNotifier {
  ImportPreview? _currentPreview;
  bool _isLoading = false;
  String? _error;
  String? _selectedFileName;

  ImportPreview? get currentPreview => _currentPreview;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedFileName => _selectedFileName;

  void clearPreview() {
    _currentPreview = null;
    _selectedFileName = null;
    _error = null;
    notifyListeners();
  }

  /// Preview transactions CSV
  Future<void> previewTransactionsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      _selectedFileName = fileName;
      notifyListeners();

      _currentPreview = await ImportService.previewTransactionsCSV(
        fileBytes,
        fileName,
        groupId,
      );
    } catch (e) {
      _error = e.toString();
      _currentPreview = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Commit transactions CSV
  Future<void> commitTransactionsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId, {
    bool allOrNothing = false,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _currentPreview = await ImportService.commitTransactionsCSV(
        fileBytes,
        fileName,
        groupId,
        allOrNothing: allOrNothing,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Preview categories CSV
  Future<void> previewCategoriesCSV(
    List<int> fileBytes,
    String fileName,
    String groupId,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      _selectedFileName = fileName;
      notifyListeners();

      _currentPreview = await ImportService.previewCategoriesCSV(
        fileBytes,
        fileName,
        groupId,
      );
    } catch (e) {
      _error = e.toString();
      _currentPreview = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Commit categories CSV
  Future<void> commitCategoriesCSV(
    List<int> fileBytes,
    String fileName,
    String groupId, {
    bool allOrNothing = false,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _currentPreview = await ImportService.commitCategoriesCSV(
        fileBytes,
        fileName,
        groupId,
        allOrNothing: allOrNothing,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Preview payment methods CSV
  Future<void> previewPaymentMethodsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      _selectedFileName = fileName;
      notifyListeners();

      _currentPreview = await ImportService.previewPaymentMethodsCSV(
        fileBytes,
        fileName,
        groupId,
      );
    } catch (e) {
      _error = e.toString();
      _currentPreview = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Commit payment methods CSV
  Future<void> commitPaymentMethodsCSV(
    List<int> fileBytes,
    String fileName,
    String groupId, {
    bool allOrNothing = false,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _currentPreview = await ImportService.commitPaymentMethodsCSV(
        fileBytes,
        fileName,
        groupId,
        allOrNothing: allOrNothing,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
