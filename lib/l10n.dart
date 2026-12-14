import 'package:flutter/material.dart';

/// Very small hand-rolled i18n: three languages, big simple strings.
/// Add a new language by adding another entry to _strings.

class Languages extends ChangeNotifier {
  static final Languages instance = Languages._();
  Languages._();

  String code = 'en'; // 'en' | 'si' | 'ta'
  double textScale = 1.0; // 1.0 | 1.15 | 1.3

  void set(String code) {
    this.code = code;
    notifyListeners();
  }

  void setTextScale(double scale) {
    textScale = scale;
    notifyListeners();
  }

  String get name => t('Language', 'භාෂාව', 'மொழி');
}

final t = _t;
String _t(String en, String si, String ta) {
  switch (Languages.instance.code) {
    case 'si':
      return si;
    case 'ta':
      return ta;
    default:
      return en;
  }
}

// Shortcut: t('English', 'සිංහල', 'தமிழ்')
