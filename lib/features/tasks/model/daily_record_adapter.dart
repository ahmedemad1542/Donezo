import 'package:hive/hive.dart';
import 'package:daily_tasks/core/constants/hive_type_ids.dart';
import 'package:daily_tasks/features/tasks/model/daily_record.dart';

class DailyRecordAdapter extends TypeAdapter<DailyRecord> {
  @override
  final int typeId = HiveTypeIds.dailyRecord;

  @override
  DailyRecord read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < count; i++) reader.readByte(): reader.read(),
    };
    return DailyRecord(
      dateKey: fields[0] as String,
      generatedAt: fields[1] as DateTime,
      finishedAt: fields[2] as DateTime?,
      startedAt: fields[3] as DateTime?,
      removedTemplateIds: (fields[4] as List?)?.cast<String>() ?? const [],
    );
  }

  @override
  void write(BinaryWriter writer, DailyRecord obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.dateKey)
      ..writeByte(1)
      ..write(obj.generatedAt)
      ..writeByte(2)
      ..write(obj.finishedAt)
      ..writeByte(3)
      ..write(obj.startedAt)
      ..writeByte(4)
      ..write(obj.removedTemplateIds);
  }
}
