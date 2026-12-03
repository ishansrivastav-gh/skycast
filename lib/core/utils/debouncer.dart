import 'dart:async';

/// Delays an action until calls stop for [delay]. Used by search so we hit
/// the geocoding API once per pause in typing instead of once per keystroke.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  Timer? _timer;

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() => _timer?.cancel();

  void dispose() => cancel();
}
