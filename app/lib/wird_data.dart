/// Shared validation for local edits and remote planner actions.
bool validWird(String collection, Map<String, Object?> fields) {
  final kind = fields['kind'], data = fields['data'];
  if (data is! Map) return false;
  bool integer(Object? n, int min, int max) => n is int && n >= min && n <= max;
  bool page(Object? n) => integer(n, 1, 604);
  bool location(Object? n) =>
      n is String &&
      RegExp(r'^\d{1,3}:\d{1,3}:\d{1,3}$').hasMatch(n) &&
      n.split(':').every((v) => int.parse(v) > 0) &&
      int.parse(n.split(':').first) <= 114;
  bool date(Object? value) {
    if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return false;
    }
    final parsed = DateTime.tryParse(value);
    return parsed != null && parsed.toIso8601String().substring(0, 10) == value;
  }

  bool start(Map data) =>
      !['start', 'startDate', 'startAt'].any(data.containsKey) ||
      (page(data['start']) &&
          date(data['startDate']) &&
          data['startAt'] is int &&
          data['startAt'] >= 0);
  if (collection == 'plan_actions') {
    if (data.containsKey('removed')) {
      return data.length == 1 &&
          data['removed'] == true &&
          (kind == 'review' || kind == 'hifz' || kind == 'quick');
    }
    final ranges = data['ranges'];
    if (ranges is! List ||
        ranges.isEmpty ||
        !ranges.every(
          (r) =>
              r is List &&
              r.length == 2 &&
              page(r[0]) &&
              page(r[1]) &&
              (r[0] as int) <= (r[1] as int),
        )) {
      return false;
    }
    return switch (kind) {
      'review' || 'quick' =>
        integer(data['amount'], 1, 604) &&
            integer(data['days'], 1, 7) &&
            start(data),
      'hifz' =>
        [
              'page',
              'half',
              'quarter',
              'ayah',
              'twoAyahs',
            ].contains(data['unit']) &&
            integer(data['recent'], 0, 604) &&
            (!data.containsKey('days') || integer(data['days'], 1, 7)),
      _ => false,
    };
  }
  if (collection != 'day_log_actions') return false;
  if (!date(fields['date'])) return false;
  return switch (kind) {
    'review' || 'quick' =>
      data['pages'] is List &&
          (data['pages'] as List).isNotEmpty &&
          (data['pages'] as List).every(page) &&
          (!data.containsKey('at') || data['at'] is int),
    'hifz' =>
      location(data['start']) &&
          location(data['end']) &&
          _compareLocations(data['start'] as String, data['end'] as String) <=
              0,
    'recent' => data['done'] is bool,
    _ => false,
  };
}

int _compareLocations(String a, String b) {
  final x = a.split(':').map(int.parse).toList(),
      y = b.split(':').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    final diff = x[i].compareTo(y[i]);
    if (diff != 0) return diff;
  }
  return 0;
}
