import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/scan_result.dart';

/// Displays either plain QR text or the URL safety rating and reasons.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.result});

  final ScanResult result;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  Future<void> _copyToClipboard(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard')),
    );
  }

  Color _verdictColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.safe:
        return Colors.green;
      case RiskLevel.suspicious:
        return Colors.orange;
      case RiskLevel.dangerous:
        return Colors.red;
    }
  }

  String _verdictLabel(RiskLevel level) {
    switch (level) {
      case RiskLevel.safe:
        return 'Safe';
      case RiskLevel.suspicious:
        return 'Suspicious';
      case RiskLevel.dangerous:
        return 'Dangerous';
    }
  }

  IconData _verdictIcon(RiskLevel level) {
    switch (level) {
      case RiskLevel.safe:
        return Icons.verified_user;
      case RiskLevel.suspicious:
        return Icons.warning_amber_rounded;
      case RiskLevel.dangerous:
        return Icons.gpp_bad;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ScanResult result = widget.result;

    return Scaffold(
      appBar: AppBar(title: const Text('Scan Result')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!result.isUrl)
            _buildPlainTextCard(result)
          else
            ..._buildUrlAnalysisCards(result),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan Another QR Code'),
          ),
        ],
      ),
    );
  }

  Widget _buildPlainTextCard(ScanResult result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.text_snippet_outlined, color: Colors.blueGrey),
                SizedBox(width: 8),
                Text(
                  'Plain Text QR Code',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SelectableText(
              result.rawText,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _copyToClipboard(result.rawText, 'Text'),
              icon: const Icon(Icons.copy),
              label: const Text('Copy Text'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildUrlAnalysisCards(ScanResult result) {
    final Color color = _verdictColor(result.riskLevel);
    final String label = _verdictLabel(result.riskLevel);
    final String url = result.url ?? result.rawText;

    return [
      // Verdict and 0-10 risk rating card
      Card(
        color: color.withValues(alpha: 0.1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(_verdictIcon(result.riskLevel), color: color, size: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      'Local Risk Rating: ${result.rating} / 10',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),

      // Extracted URL card (never opened automatically)
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Detected URL (not opened)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SelectableText(url, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _copyToClipboard(url, 'Link'),
                icon: const Icon(Icons.copy),
                label: const Text('Copy Link'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),

      // Plain-language reasons card
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Safety Check Details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (result.reasons.isEmpty)
                const Text('No suspicious patterns found in local checks.')
              else
                ...result.reasons.map(
                  (reason) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.circle, size: 8, color: color),
                        const SizedBox(width: 10),
                        Expanded(child: Text(reason)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }
}
