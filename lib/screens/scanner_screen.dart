import 'package:flutter/material.dart';

import '../logic/url_analyzer.dart';
import '../models/scan_result.dart';
import '../services/history_storage.dart';
import 'history_screen.dart';
import 'result_screen.dart';

/// Simulated QR scanner for Chrome testing.
/// Later, mobile_scanner will replace the text box and call [_handleScannedText].
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  // Reads the text pasted by the user into the input box.
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  /// Single entry point for scanned text.
  /// Later, the camera scanner's onDetect callback will call this exact method.
  Future<void> _handleScannedText(String rawText) async {
    final String cleaned = rawText.trim();
    if (cleaned.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please paste a URL or some text first.')),
      );
      return;
    }

    // Run local URL detection and safety checks without opening any link.
    final ScanResult result = UrlAnalyzer.analyze(cleaned);

    // Save to in-memory history before showing the result screen.
    HistoryStorage.instance.addScan(result);

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ResultScreen(result: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QRShield (Web Test Mode)'),
        actions: [
          IconButton(
            tooltip: 'Scan History',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const HistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          // Keeps the layout neat and readable on wide Chrome browser windows.
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.qr_code_2,
                  size: 72,
                  color: Colors.teal,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Simulate a QR Scan',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Camera scanning requires a real phone. Paste any URL or plain text below to test QRShield in Chrome.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _inputController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'QR Code Content',
                    hintText: 'e.g. http://paypa1-login.com/verify or Hello world',
                    border: OutlineInputBorder(),
                  ),
                  // Pressing Enter also triggers the simulated scan.
                  onSubmitted: _handleScannedText,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _handleScannedText(_inputController.text),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
