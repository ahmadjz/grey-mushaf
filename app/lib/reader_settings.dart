import 'dart:ui';

/// Device-local display preference, deliberately separate from word actions.
const minArrowSize = 44.0;
const maxArrowSize = 96.0;

abstract class ReaderSettings {
  bool get darkMode;
  Future<void> saveDarkMode(bool dark);
  int get greyLevel;
  int get darkLevel;
  bool get arrowsShown;
  Map<String, Offset> get arrowSpots;
  bool? get blackWhite;
  Future<void> saveBlackWhite(bool on);
  Future<void> saveDarkLevel(int level);
  Future<void> saveGreyLevel(int level);
  Future<void> saveArrowsShown(bool shown);
  Future<void> saveArrowSpot(String key, Offset spot);
  double? get arrowSize;
  Future<void> saveArrowSize(double size);
  bool get pageEdges;
  Future<void> savePageEdges(bool on);
}
