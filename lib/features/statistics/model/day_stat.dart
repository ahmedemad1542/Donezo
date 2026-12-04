import 'package:equatable/equatable.dart';

class DayStat extends Equatable {
  const DayStat({
    required this.dateKey,
    required this.completed,
    required this.total,
  });

  final String dateKey;
  final int completed;
  final int total;

  int get incomplete => total - completed;
  double get rate => total == 0 ? 0 : completed / total;
  int get percentage => (rate * 100).round();

  @override
  List<Object?> get props => [dateKey, completed, total];
}
