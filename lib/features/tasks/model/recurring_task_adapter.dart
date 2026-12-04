import 'package:hive/hive.dart';
import 'package:daily_tasks/core/constants/hive_type_ids.dart';
import 'package:daily_tasks/features/tasks/model/recurrence_type.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';

class RecurringTaskAdapter extends TypeAdapter<RecurringTask> {
  @override
  final int typeId = HiveTypeIds.recurringTask;

  @override
  RecurringTask read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return RecurringTask(
      id: fields[0] as String,
      title: fields[1] as String,
      notes: fields[2] as String? ?? '',
      recurrenceType: fields[3] as RecurrenceType,
      weekdays: (fields[4] as List?)?.cast<int>() ?? const [],
      startDate: fields[5] as DateTime,
      endDate: fields[6] as DateTime?,
      isActive: fields[7] as bool? ?? true,
      createdAt: fields[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, RecurringTask obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.notes)
      ..writeByte(3)
      ..write(obj.recurrenceType)
      ..writeByte(4)
      ..write(obj.weekdays)
      ..writeByte(5)
      ..write(obj.startDate)
      ..writeByte(6)
      ..write(obj.endDate)
      ..writeByte(7)
      ..write(obj.isActive)
      ..writeByte(8)
      ..write(obj.createdAt);
  }
}
