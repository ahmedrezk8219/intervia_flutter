import 'package:flutter/foundation.dart';

/// Safe auth-flow diagnostics. Never include credential, token, or user values.
class AuthFlowDiagnostics {
  static final _emailPattern = RegExp(r'[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}');
  static final _secretPattern = RegExp(
    r'(password|accessToken|refreshToken|authorization|email|fullName|userId)\s*[:=]\s*[^,\n;]+',
    caseSensitive: false,
  );
  static final _longValuePattern = RegExp(r'\b[A-Za-z0-9_-]{40,}\b');

  static void stage(int number, String name,
      {required bool success, String? detail}) {
    if (!kDebugMode) return;
    final result = success ? 'OK' : 'FAILED';
    final suffix =
        detail == null || detail.isEmpty ? '' : ' | ${sanitize(detail)}';
    debugPrint('[auth-flow] STAGE $number $result: $name$suffix');
  }

  static String responseSummary(dynamic body) {
    if (body is! Map) return 'bodyType=${body.runtimeType}';
    final success = body['success'];
    final message = body['message'];
    final errors = body['errors'];
    final data = body['data'];
    final dataShape = data is Map
        ? 'dataKeys=${data.keys.map((key) => key.toString()).join(',')}'
        : 'dataType=${data == null ? 'null' : data.runtimeType}';
    final safeMessage = message is String ? sanitize(message) : 'unavailable';
    final safeErrors = errors is List
        ? errors.map((value) => sanitize(value.toString())).join(' ; ')
        : 'none';
    return 'success=$success message="$safeMessage" errors="$safeErrors" $dataShape';
  }

  static String sanitize(String value) => value
      .replaceAll(_emailPattern, '[redacted-email]')
      .replaceAllMapped(_secretPattern, (match) => '${match[1]}=[redacted]')
      .replaceAll(_longValuePattern, '[redacted-value]')
      .replaceAll(
          RegExp(r'Bearer\s+\S+', caseSensitive: false), 'Bearer [redacted]');
}
