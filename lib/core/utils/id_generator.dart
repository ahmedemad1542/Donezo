abstract final class IdGenerator {
  static int _counter = 0;

  static String next() {
    _counter = (_counter + 1) % 1296;
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final suffix = _counter.toRadixString(36).padLeft(2, '0');
    return '$time$suffix';
  }
}
