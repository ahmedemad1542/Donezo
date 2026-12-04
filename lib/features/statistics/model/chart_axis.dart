class ChartAxis {
  const ChartAxis({required this.maxY, required this.interval});

  factory ChartAxis.forCount(int highest) {
    final top = highest < 1 ? 1 : highest;
    final interval = top <= 5
        ? 1.0
        : top <= 10
            ? 2.0
            : top <= 20
                ? 5.0
                : 10.0;
    return ChartAxis(
      maxY: (top / interval).ceil() * interval,
      interval: interval,
    );
  }

  static const ChartAxis percent = ChartAxis(maxY: 100, interval: 25);

  final double maxY;
  final double interval;
}
