/// Overall safety category shown to the user.
enum RiskLevel { safe, suspicious, dangerous }

/// Holds the result of analyzing a scanned QR code.
class ScanResult {
  const ScanResult({
    required this.rawText,
    required this.isUrl,
    this.url,
    required this.score,
    required this.rating,
    required this.riskLevel,
    required this.reasons,
  });

  /// Exact text decoded from the QR code.
  final String rawText;

  /// True when the QR code contains a web link; false for plain text.
  final bool isUrl;

  /// Extracted URL when [isUrl] is true, otherwise null.
  final String? url;

  /// Total risk points from local checks (0 to 100).
  final int score;

  /// Risk rating out of 10 shown on screen (0 = safest, 10 = most dangerous).
  final int rating;

  /// Verdict derived from [rating].
  final RiskLevel riskLevel;

  /// Plain-language explanations for each safety check that failed.
  final List<String> reasons;
}
