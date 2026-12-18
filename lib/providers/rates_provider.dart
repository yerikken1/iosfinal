import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/exchange_rate.dart';
import '../services/currency_converter.dart';
import '../services/exchange_rate_service.dart';
import '../services/local_store.dart';

/// What the rates screen should show right now.
enum RatesStatus { loading, success, error }

/// Holds the downloaded currency rates and the state of the request.
///
/// The last rates are also saved on the device, so amounts can be converted
/// without a network.
class RatesProvider extends ChangeNotifier {
  RatesProvider(this._service, [this._store]) {
    final saved = _store?.loadRates();
    if (saved != null) {
      _converter = CurrencyConverter(saved.tengePerUnit);
      _ratesDate = saved.date;
    }
  }

  final ExchangeRateService _service;
  final LocalStore? _store;
  CurrencyConverter _converter = const CurrencyConverter({});
  DateTime? _ratesDate;
  Future<void>? _update;
  bool _updated = false;
  bool _disposed = false;

  RatesStatus _status = RatesStatus.loading;
  List<ExchangeRate> _rates = const [];
  RatesError? _error;
  Future<void>? _request;
  bool _started = false;

  RatesStatus get status => _status;
  List<ExchangeRate> get rates => List.unmodifiable(_rates);

  /// Set while [status] is [RatesStatus.error].
  RatesError? get error => _error;

  /// Converts at the newest rates known, downloaded now or saved earlier.
  CurrencyConverter get converter => _converter;

  /// When those rates were downloaded; null when there are none.
  DateTime? get ratesDate => _ratesDate;

  /// Gets fresh rates for the conversions, once per launch.
  Future<void> updateOnce() => _updated ? Future.value() : updateQuietly();

  /// Gets fresh rates for the conversions without touching the state of the
  /// rates screen. A failure keeps the saved rates.
  Future<void> updateQuietly() {
    _updated = true;
    return _update ??= _download().whenComplete(() => _update = null);
  }

  Future<void> _download() async {
    try {
      final rates = await _service.fetchRates();
      if (!_disposed) {
        _remember(rates);
        notifyListeners();
      }
    } on RatesException {
      // Nothing to show here: the screens say when a rate is missing.
    }
  }

  void _remember(List<ExchangeRate> rates) {
    final prices = {for (final rate in rates) rate.code: rate.tengePerUnit};
    final now = DateTime.now();
    _converter = CurrencyConverter(prices);
    _ratesDate = now;
    unawaited(_store?.saveRates(prices, now));
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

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
      _remember(_rates);
      _status = RatesStatus.success;
      _error = null;
    } on RatesException catch (e) {
      _error = e.error;
      _status = RatesStatus.error;
    }
    notifyListeners();
  }
}
