import 'dart:convert';
import 'dart:io';

/// Debug-mode NDJSON logger for agent session 9ed28e.
void agentDebugLog({
  required String location,
  required String message,
  required String hypothesisId,
  Map<String, Object?> data = const {},
  String runId = 'pre-fix',
}) {
  // #region agent log
  final payload = <String, Object?>{
    'sessionId': '9ed28e',
    'runId': runId,
    'hypothesisId': hypothesisId,
    'location': location,
    'message': message,
    'data': data,
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  };
  try {
    File(
      '/home/kalind7/visual_studio_projects/new_vwa/VWA/.cursor/debug-9ed28e.log',
    ).writeAsStringSync('${jsonEncode(payload)}\n', mode: FileMode.append);
  } catch (_) {}
  // #endregion
}
