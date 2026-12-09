import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/history_storage.dart';
import 'result_screen.dart';

/// Displays recent scans stored in memory while testing in Chrome.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ScanResult> _scans = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _scans = HistoryStorage.instance.getAllScans();
    });
  }

  void _deleteScan(int id) {
    HistoryStorage.instance.deleteScan(id);
    _loadHistory();
  }

  Future<void> _confirmClearAll() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Scan History?'),
        content: const Text(
          'This will clear all scans from your current session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    HistoryStorage.instance.clearHistory();
    _loadHistory();
  }

  Color _badgeColor(ScanResult scan) {
    if (!scan.isUrl) return Colors.blueGrey;
    switch (scan.riskLevel) {
      case RiskLevel.safe:
        return Colors.green;
      case RiskLevel.suspicious:
        return Colors.orange;
      case RiskLevel.dangerous:
        return Colors.red;
    }
  }

  String _badgeLabel(ScanResult scan) {
    if (!scan.isUrl) return 'Text';
    switch (scan.riskLevel) {
      case RiskLevel.safe:
        return 'Safe (${scan.rating}/10)';
      case RiskLevel.suspicious:
        return 'Suspicious (${scan.rating}/10)';
      case RiskLevel.dangerous:
        return 'Dangerous (${scan.rating}/10)';
    }
  }

  /// Formats a DateTime cleanly without needing an external package.
  String _formatTime(DateTime date) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(date.hour)}:${twoDigits(date.minute)}:${twoDigits(date.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan History (Session)'),
        actions: [
          if (_scans.isNotEmpty)
            IconButton(
              tooltip: 'Clear All History',
              onPressed: _confirmClearAll,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: _scans.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No scans yet in this session.\nPaste a link or text on the home screen to test.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _scans.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final ScanResult scan = _scans[index];
                    final Color color = _badgeColor(scan);
                    final String preview = scan.url ?? scan.rawText;

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.15),
                          child: Icon(
                            scan.isUrl ? Icons.link : Icons.text_snippet_outlined,
                            color: color,
                          ),
                        ),
                        title: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${_badgeLabel(scan)} • ${_formatTime(scan.scannedAt)}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete scan',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteScan(scan.id),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => ResultScreen(result: scan),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
