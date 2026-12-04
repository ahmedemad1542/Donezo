import 'package:hive/hive.dart';
import 'package:daily_tasks/core/constants/hive_type_ids.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';

class DailyTaskAdapter extends TypeAdapter<DailyTask> {
  @override
  final int typeId = HiveTypeIds.dailyTask;

  @override
  DailyTask read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return DailyTask(
      id: fields[0] as String,
      templateId: fields[1] as String?,
      dateKey: fields[2] as String,
      title: fields[3] as String,
      notes: fields[4] as String? ?? '',
      isCompleted: fields[5] as bool? ?? false,
      completedAt: fields[6] as DateTime?,
      sortOrder: fields[7] as int? ?? 0,
      createdAt: fields[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DailyTask obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.templateId)
      ..writeByte(2)
      ..write(obj.dateKey)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.isCompleted)
      ..writeByte(6)
      ..write(obj.completedAt)
      ..writeByte(7)
      ..write(obj.sortOrder)
      ..writeByte(8)
      ..write(obj.createdAt);
  }
}
