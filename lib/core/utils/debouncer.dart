import 'dart:async';

import 'package:flutter/foundation.dart';

/// Runs only the last of several quick calls, once [delay] has passed.
///
/// Used by the search field so the list is not re-filtered on every key.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;
  Timer? _timer;

  /// Schedules [action], dropping the one scheduled before it.
  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Drops the scheduled action, if any.
  void cancel() => _timer?.cancel();

  void dispose() => cancel();
}
