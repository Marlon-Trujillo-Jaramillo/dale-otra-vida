/// Counts hits per key in a sliding time window, in memory (one server
/// process). Enough against a script in a loop; it resets on restart.
class SlidingLimit {
  SlidingLimit({required this.max, required this.window});

  final int max;
  final Duration window;
  final _hits = <String, List<DateTime>>{};

  /// Records a hit for [key] and returns false when it goes over [max].
  bool tryHit(String key) {
    final now = DateTime.now();
    _hits.removeWhere((_, times) {
      times.removeWhere((t) => now.difference(t) >= window);
      return times.isEmpty;
    });
    final times = _hits.putIfAbsent(key, () => []);
    if (times.length >= max) return false;
    times.add(now);
    return true;
  }

  /// For tests only.
  void reset() => _hits.clear();
}
