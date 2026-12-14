import 'dart:async';

import 'package:flutter/material.dart';

import '../data/storage/local_store.dart';

/// Holds the chosen light, dark or system theme and remembers it.
class ThemeController extends ChangeNotifier {
  ThemeController(this._store) : _mode = _store.loadThemeMode();

  final LocalStore _store;
  ThemeMode _mode;

  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    if (mode == _mode) {
      return;
    }
    _mode = mode;
    unawaited(_store.saveThemeMode(mode));
    notifyListeners();
  }
}
