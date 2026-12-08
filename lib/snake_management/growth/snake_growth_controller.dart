class SnakeGrowthController {
  SnakeGrowthController({
    required this.initialLength,
    required this.minLength,
    required this.maxLength,
  }) : assert(initialLength >= minLength),
       assert(initialLength <= maxLength) {
    if (initialLength < 1 || minLength < 1 || maxLength < minLength) {
      throw ArgumentError('Invalid snake length configuration');
    }
  }

  final int initialLength;
  final int minLength;
  final int maxLength;

  int _pendingGrowth = 0;
  int _currentLength = 0;

  int get currentLength => _currentLength == 0 ? initialLength : _currentLength;
  int get pendingGrowth => _pendingGrowth;

  void reset() {
    _pendingGrowth = 0;
    _currentLength = initialLength;
  }

  void requestGrowth([int count = 1]) {
    if (count < 1) return;
    final available = maxLength - currentLength;
    _pendingGrowth += count.clamp(0, available);
  }

  int consumePendingGrowth() {
    final count = _pendingGrowth;
    _pendingGrowth = 0;
    if (count == 0) return 0;
    final newLength = (currentLength + count).clamp(minLength, maxLength);
    final applied = newLength - currentLength;
    _currentLength = newLength;
    return applied;
  }
}
