import 'dart:async';

/// Retarde une action jusqu'à ce que l'utilisateur arrête de taper (SEARCH-02 : 300 ms).
class Debouncer {
  Debouncer([this.delay = const Duration(milliseconds: 300)]);

  final Duration delay;
  Timer? _timer;

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() => _timer?.cancel();
}
