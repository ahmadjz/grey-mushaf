/// Normalize server-supplied UI text without changing its stored value.
String latinDigits(String text) => text.replaceAllMapped(
  RegExp('[٠-٩]'),
  (match) => '٠١٢٣٤٥٦٧٨٩'.indexOf(match[0]!).toString(),
);

/// Keep a generated numeric group in logical order inside surrounding RTL text.
String ltrNumberGroup(String value) => '\u2066$value\u2069';
