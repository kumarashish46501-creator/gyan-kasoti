/// Security hardening utilities for external API requests and untrusted payloads.
class SecurityUtils {
  /// Only allow requests to these trusted, verified HTTPS public API hosts.
  static const Set<String> allowedHosts = {
    'opentdb.com',
    'the-trivia-api.com',
    'restcountries.com',
    'en.wikipedia.org',
    'gu.wikipedia.org',
    'api.mymemory.translated.net',
  };

  /// Maximum allowed API payload size (512 KB) to prevent memory exhaustion.
  static const int maxResponseBytes = 512 * 1024;

  /// Validates that [url] uses HTTPS and belongs to an allowlisted host.
  static Uri? validateTrustedUri(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.scheme.toLowerCase() != 'https') return null;
    final host = uri.host.toLowerCase();
    if (!allowedHosts.contains(host)) return null;
    return uri;
  }

  /// Strips script/HTML tags, control chars, and enforces safe length limits.
  static String sanitizeText(String input, {int maxLength = 320}) {
    var out = input
        .replaceAll(RegExp(r'<script[^>]*>.*?</script>', caseSensitive: false, dotAll: true), '')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .trim();
    if (out.length > maxLength) {
      out = '${out.substring(0, maxLength - 3).trim()}...';
    }
    return out;
  }
}
