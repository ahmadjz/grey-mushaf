/// Normalize server-supplied UI text without changing its stored value.
String latinDigits(String text) => text.replaceAllMapped(
  RegExp('[٠-٩]'),
  (match) => '٠١٢٣٤٥٦٧٨٩'.indexOf(match[0]!).toString(),
);
