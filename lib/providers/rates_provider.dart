import 'package:flutter/foundation.dart';

import '../models/exchange_rate.dart';
import '../services/exchange_rate_service.dart';

/// What the rates screen should show right now.
enum RatesStatus { loading, success, error }

/// Holds the downloaded currency rates and the state of the request.
class RatesProvider extends ChangeNotifier {
  RatesProvider(this._service);

  final ExchangeRateService _service;

  RatesStatus _status = RatesStatus.loading;
  List<ExchangeRate> _rates = const [];
  RatesError? _error;
  Future<void>? _request;
  bool _started = false;

  RatesStatus get status => _status;
  List<ExchangeRate> get rates => List.unmodifiable(_rates);

  /// Set while [status] is [RatesStatus.error].
  RatesError? get error => _error;

  /// Downloads the rates the first time it is called and does nothing later.
  void loadIfNeeded() {
    if (!_started) {
      load();
    }
  }

  /// Downloads the rates again after the API key changed, but only when the
  /// rates tab was opened before; otherwise nothing is shown yet.
  void reloadIfStarted() {
    if (_started) {
      load();
    }
  }

  /// Shows the loading indicator and downloads the rates. Also used by Retry.
  Future<void> load() {
    _status = RatesStatus.loading;
    _error = null;
    notifyListeners();
    return refresh();
  }

  /// Downloads the rates while the current list stays on screen.
  Future<void> refresh() {
    _started = true;
    return _request ??= _fetch().whenComplete(() => _request = null);
  }

  Future<void> _fetch() async {
    try {
      _rates = await _service.fetchRates();
      _status = RatesStatus.success;
      _error = null;
    } on RatesException catch (e) {
      _error = e.error;
      _status = RatesStatus.error;
    }
    notifyListeners();
  }
}
