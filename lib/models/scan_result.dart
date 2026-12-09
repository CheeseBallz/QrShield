/// Overall safety category shown to the user.
enum RiskLevel { safe, suspicious, dangerous }

/// Holds the result of analyzing one scanned QR code.
class ScanResult {
  const ScanResult({
    required this.id,
    required this.rawText,
    required this.isUrl,
    this.url,
    required this.score,
    required this.rating,
    required this.riskLevel,
    required this.reasons,
    required this.scannedAt,
  });

  /// Simple unique ID used to delete an item from history.
  final int id;

  /// Exact text from the QR code (or pasted into the test box).
  final String rawText;

  /// True when a web link was found; false when it is just plain text.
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

  /// Local date and time when this scan happened.
  final DateTime scannedAt;
}
