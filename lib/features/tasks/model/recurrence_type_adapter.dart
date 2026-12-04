import 'package:hive/hive.dart';
import 'package:daily_tasks/core/constants/hive_type_ids.dart';
import 'package:daily_tasks/features/tasks/model/recurrence_type.dart';

class RecurrenceTypeAdapter extends TypeAdapter<RecurrenceType> {
  @override
  final int typeId = HiveTypeIds.recurrenceType;

  @override
  RecurrenceType read(BinaryReader reader) =>
      RecurrenceType.values[reader.readByte()];

  @override
  void write(BinaryWriter writer, RecurrenceType obj) =>
      writer.writeByte(obj.index);
}
