import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_strings.dart';
import '../models/app_language.dart';
import '../services/local_store.dart';

/// Holds the chosen interface language and remembers it.
class LocaleController extends ChangeNotifier {
  LocaleController(this._store) : _language = _store.loadLanguage() {
    AppStrings.language = _language;
  }

  final LocalStore _store;
  AppLanguage _language;

  AppLanguage get language => _language;

  void setLanguage(AppLanguage language) {
    if (language == _language) {
      return;
    }
    _language = language;
    AppStrings.language = language;
    unawaited(_store.saveLanguage(language));
    notifyListeners();
  }
}
