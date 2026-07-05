/// Shared date formatting — display dates as yyyy-mm-dd across the app.
class AppDateFormatter {
  const AppDateFormatter._();

  static String formatYyyyMmDd(Object? value) {
    if (value == null) {
      return _todayYyyyMmDd();
    }

    final text = '$value'.trim();
    if (text.isEmpty) {
      return _todayYyyyMmDd();
    }

    final lower = text.toLowerCase();
    if (lower == 'today') {
      return _todayYyyyMmDd();
    }
    if (lower == 'tomorrow') {
      return _tomorrowYyyyMmDd();
    }

    final isoMatch = RegExp(r'^(\d{4}-\d{2}-\d{2})').firstMatch(text);
    if (isoMatch != null) {
      return isoMatch.group(1)!;
    }

    final parsed = DateTime.tryParse(text);
    if (parsed != null) {
      return _formatDateTime(parsed.toLocal());
    }

    return text;
  }

  static String _todayYyyyMmDd() => _formatDateTime(DateTime.now());

  static String _tomorrowYyyyMmDd() =>
      _formatDateTime(DateTime.now().add(const Duration(days: 1)));

  static String _formatDateTime(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
