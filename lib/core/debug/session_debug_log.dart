import 'dart:convert';
import 'dart:io';

/// Temporary session instrumentation — remove after verification.
void sessionDebugLog({
  required String location,
  required String message,
  required Map<String, dynamic> data,
  String hypothesisId = '',
  String runId = 'verify',
}) {
  // #region agent log
  try {
    File(
      '/home/kalind7/visual_studio_projects/new_vwa/VWA/.cursor/debug-74fb0b.log',
    ).writeAsStringSync(
      '${jsonEncode({
        'sessionId': '74fb0b',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'location': location,
        'message': message,
        'data': data,
        if (hypothesisId.isNotEmpty) 'hypothesisId': hypothesisId,
        'runId': runId,
      })}\n',
      mode: FileMode.append,
    );
  } catch (_) {}
  // #endregion
}
