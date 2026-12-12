import 'package:flutter/material.dart';

enum ReaderMenuAction {
  flagged('صفحات الكلمات المعلّمة'),
  wird('الورد'),
  jump('انتقال سريع'),
  settings('الإعدادات');

  const ReaderMenuAction(this.label);
  final String label;
}

PopupMenuItem<String> readerMenuItem(ReaderMenuAction action) =>
    PopupMenuItem(value: action.name, child: Text(action.label));
