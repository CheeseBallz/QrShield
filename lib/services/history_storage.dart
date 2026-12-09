import '../models/scan_result.dart';

/// Stores scan history in memory for Chrome testing.
/// Note: In-memory history resets when you refresh or close the browser tab.
/// Later, when running on an Android phone, we will swap this class to use SQLite.
class HistoryStorage {
  HistoryStorage._();

  /// Single shared instance used across screens.
  static final HistoryStorage instance = HistoryStorage._();

  // Simple in-memory list holding scans from newest to oldest.
  final List<ScanResult> _scans = [];

  /// Adds a new scan to the top of the list.
  void addScan(ScanResult result) {
    _scans.insert(0, result);
  }

  /// Returns a copy of all saved scans (newest first).
  List<ScanResult> getAllScans() {
    return List<ScanResult>.unmodifiable(_scans);
  }

  /// Deletes one scan by its [id].
  void deleteScan(int id) {
    _scans.removeWhere((scan) => scan.id == id);
  }

  /// Clears every saved scan from memory.
  void clearHistory() {
    _scans.clear();
  }
}
