import '../models/scan_result.dart';

/// Analyzes QR code text, detects URLs, and runs local safety checks.
class UrlAnalyzer {
  static int _nextId = 1;

  // Common link shorteners that hide the real destination website.
  static const List<String> _urlShorteners = [
    'bit.ly',
    'tinyurl.com',
    't.co',
    'goo.gl',
    'ow.ly',
    'is.gd',
    'buff.ly',
    'rebrand.ly',
    'rb.gy',
    'shorturl.at',
    'cutt.ly',
  ];

  // Popular brands often copied by phishing sites, paired with real domains.
  static const Map<String, List<String>> _brandDomains = {
    'google': ['google.com', 'youtube.com', 'gmail.com'],
    'paypal': ['paypal.com'],
    'apple': ['apple.com', 'icloud.com'],
    'microsoft': ['microsoft.com', 'live.com', 'outlook.com', 'office.com'],
    'amazon': ['amazon.com', 'amzn.to'],
    'facebook': ['facebook.com', 'fb.com'],
    'instagram': ['instagram.com'],
    'netflix': ['netflix.com'],
  };

  // Words commonly found in scam or credential-stealing links.
  static const List<String> _suspiciousKeywords = [
    'login',
    'verify',
    'secure',
    'account',
    'update',
    'password',
    'confirm',
    'wallet',
    'banking',
    'urgent',
    'suspended',
    'claim',
    'winner',
  ];

  /// Scans [rawText] for a URL and returns a [ScanResult] with local checks.
  static ScanResult analyze(String rawText) {
    final int id = _nextId++;
    final DateTime now = DateTime.now();
    final String? detectedUrl = extractUrl(rawText);

    // If no URL is found, treat the QR code as harmless plain text.
    if (detectedUrl == null) {
      return ScanResult(
        id: id,
        rawText: rawText,
        isUrl: false,
        score: 0,
        rating: 0,
        riskLevel: RiskLevel.safe,
        reasons: const [],
        scannedAt: now,
      );
    }

    final Uri? uri = Uri.tryParse(detectedUrl);
    if (uri == null || uri.host.isEmpty) {
      return ScanResult(
        id: id,
        rawText: rawText,
        isUrl: true,
        url: detectedUrl,
        score: 40,
        rating: 4,
        riskLevel: RiskLevel.suspicious,
        reasons: const ['Link format looks malformed or unusual.'],
        scannedAt: now,
      );
    }

    int score = 0;
    final List<String> reasons = [];
    final String host = uri.host.toLowerCase();

    // 1. Missing HTTPS encryption
    if (uri.scheme.toLowerCase() != 'https') {
      score += 25;
      reasons.add('Link does not use HTTPS encryption.');
    }

    // 2. Raw IP address used instead of a domain name
    if (_isIpAddress(host)) {
      score += 30;
      reasons.add('Uses a raw IP address instead of a domain name.');
    }

    // 3. '@' symbol can hide the real destination domain before it
    if (detectedUrl.contains('@') || uri.userInfo.isNotEmpty) {
      score += 25;
      reasons.add(
        "Contains an '@' symbol, which can hide the real website address.",
      );
    }

    // 4. Punycode ('xn--') can disguise look-alike foreign characters
    if (host.split('.').any((label) => label.startsWith('xn--'))) {
      score += 30;
      reasons.add(
        "Uses punycode ('xn--'), which can disguise look-alike characters.",
      );
    }

    // 5. Known URL shorteners hide the final destination
    if (_isUrlShortener(host)) {
      score += 20;
      reasons.add(
        'Uses a URL shortener, hiding where the link actually goes.',
      );
    }

    // 6. Look-alike brand names (typosquatting or unofficial brand domains)
    final String? imitatedBrand = _findLookalikeBrand(host);
    if (imitatedBrand != null) {
      score += 35;
      reasons.add(
        'Looks similar to $imitatedBrand, but is not an official $imitatedBrand site.',
      );
    }

    // 7. Urgent or credential-harvesting keywords in the URL
    final List<String> matchedKeywords = _findSuspiciousKeywords(uri);
    if (matchedKeywords.isNotEmpty) {
      score += 15;
      reasons.add(
        'Contains suspicious keyword(s): ${matchedKeywords.join(', ')}.',
      );
    }

    // Cap score at 100 and convert it to a 0-10 rating.
    final int cappedScore = score.clamp(0, 100);
    final int rating = (cappedScore / 10).round().clamp(0, 10);

    return ScanResult(
      id: id,
      rawText: rawText,
      isUrl: true,
      url: detectedUrl,
      score: cappedScore,
      rating: rating,
      riskLevel: _verdictForRating(rating),
      reasons: reasons,
      scannedAt: now,
    );
  }

  /// Extracts a URL from [rawText], or returns null if the text is not a link.
  static String? extractUrl(String rawText) {
    final String trimmed = rawText.trim();
    if (trimmed.isEmpty) return null;

    // First look for an explicit http:// or https:// link anywhere in the text.
    final RegExp explicitUrlPattern = RegExp(
      r'https?://[^\s]+',
      caseSensitive: false,
    );
    final Match? explicitMatch = explicitUrlPattern.firstMatch(trimmed);
    if (explicitMatch != null) {
      final String candidate = _stripTrailingPunctuation(explicitMatch.group(0)!);
      final Uri? uri = Uri.tryParse(candidate);
      if (uri != null && uri.host.isNotEmpty) {
        return candidate;
      }
    }

    // Also detect bare domains (e.g. "bit.ly/abc") when there are no spaces.
    if (!trimmed.contains(RegExp(r'\s'))) {
      final RegExp bareDomainPattern = RegExp(
        r'^[a-z0-9-]+(\.[a-z0-9-]+)+([/:?#][^\s]*)?$',
        caseSensitive: false,
      );
      if (bareDomainPattern.hasMatch(trimmed)) {
        // Treat scheme-less domains as http:// so missing HTTPS is still flagged.
        final String candidate = 'http://$trimmed';
        final Uri? uri = Uri.tryParse(candidate);
        final String lastLabel = uri?.host.split('.').last ?? '';
        if (uri != null && RegExp(r'^[a-zA-Z]{2,}$').hasMatch(lastLabel)) {
          return candidate;
        }
      }
    }

    return null;
  }

  static String _stripTrailingPunctuation(String input) {
    return input.replaceFirst(RegExp(r'[.,);!?]+$'), '');
  }

  static bool _isIpAddress(String host) {
    final RegExp ipv4Pattern = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');
    if (ipv4Pattern.hasMatch(host)) return true;
    // IPv6 hosts contain colons (e.g. [::1]).
    return host.contains(':');
  }

  static bool _isUrlShortener(String host) {
    for (final String domain in _urlShorteners) {
      if (host == domain || host.endsWith('.$domain')) {
        return true;
      }
    }
    return false;
  }

  static String? _findLookalikeBrand(String host) {
    // Normalize common number-to-letter swaps used in fake domains.
    final String normalizedAsL = host
        .replaceAll('0', 'o')
        .replaceAll('1', 'l')
        .replaceAll('3', 'e')
        .replaceAll('5', 's');
    final String normalizedAsI = host
        .replaceAll('0', 'o')
        .replaceAll('1', 'i')
        .replaceAll('3', 'e')
        .replaceAll('5', 's');

    for (final MapEntry<String, List<String>> entry in _brandDomains.entries) {
      final String brand = entry.key;
      final List<String> officialDomains = entry.value;

      final bool isOfficial = officialDomains.any(
        (official) => host == official || host.endsWith('.$official'),
      );
      if (isOfficial) continue;

      final bool matchesLookalike =
          host.contains(brand) ||
          normalizedAsL.contains(brand) ||
          normalizedAsI.contains(brand);

      if (matchesLookalike) {
        return brand;
      }
    }
    return null;
  }

  static List<String> _findSuspiciousKeywords(Uri uri) {
    final String combined = '${uri.host}${uri.path}?${uri.query}'.toLowerCase();
    return _suspiciousKeywords.where(combined.contains).toList();
  }

  static RiskLevel _verdictForRating(int rating) {
    if (rating <= 2) return RiskLevel.safe;
    if (rating <= 5) return RiskLevel.suspicious;
    return RiskLevel.dangerous;
  }
}
