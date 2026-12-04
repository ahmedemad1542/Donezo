import 'package:daily_tasks/core/utils/id_generator.dart';
import 'package:daily_tasks/features/tasks/model/daily_record.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';
import 'package:daily_tasks/features/tasks/model/task_limits.dart';
import 'package:daily_tasks/features/tasks/model/day_workflow_exception.dart';
import 'package:daily_tasks/features/tasks/repository/daily_record_repository.dart';
import 'package:daily_tasks/features/tasks/repository/daily_task_generator.dart';
import 'package:daily_tasks/features/tasks/repository/daily_task_repository.dart';
import 'package:daily_tasks/features/tasks/repository/day_repository.dart';
import 'package:daily_tasks/features/tasks/repository/recurring_task_repository.dart';

class DayRepositoryImpl implements DayRepository {
  DayRepositoryImpl({
    required RecurringTaskRepository recurringTasks,
    required DailyTaskRepository dailyTasks,
    required DailyRecordRepository records,
    DailyTaskGenerator generator = const DailyTaskGenerator(),
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : _recurringTasks = recurringTasks,
        _dailyTasks = dailyTasks,
        _records = records,
        _generator = generator,
        _clock = clock ?? DateTime.now,
        _idGenerator = idGenerator ?? IdGenerator.next;

  final RecurringTaskRepository _recurringTasks;
  final DailyTaskRepository _dailyTasks;
  final DailyRecordRepository _records;
  final DailyTaskGenerator _generator;
  final DateTime Function() _clock;
  final String Function() _idGenerator;

  @override
  Stream<void> get templatesChanged => _recurringTasks.changes;

  @override
  Future<DayPlan> loadDay(String dateKey) async {
    await _finishStaleDays(dateKey);

    var record = await _records.getByDate(dateKey);
    if (record == null) {
      record = DailyRecord(dateKey: dateKey, generatedAt: _clock());
      await _generateInto(record);
      await _records.save(record);
    } else if (record.status == DayStatus.planning) {
      await _generateInto(record);
    }
    return _plan(record);
  }

  @override
  Future<DayPlan> addTask(
    String dateKey, {
    required String title,
    String notes = '',
  }) async {
    final record = await _requireRecord(dateKey);
    _requireStructureEditable(record);
    final cleanTitle = _cleanTitle(title);
    final existing = await _dailyTasks.getByDate(dateKey);
    await _dailyTasks.save(
      DailyTask(
        id: '${dateKey}_m_${_idGenerator()}',
        dateKey: dateKey,
        title: cleanTitle,
        notes: _cleanNotes(notes),
        sortOrder: DailyTaskGenerator.nextSortOrder(existing),
        createdAt: _clock(),
      ),
    );
    return _plan(record);
  }

  @override
  Future<DayPlan> updateTask(
    String taskId, {
    required String title,
    String notes = '',
  }) async {
    final task = await _requireTask(taskId);
    final record = await _requireRecord(task.dateKey);
    _requireStructureEditable(record);
    await _dailyTasks.save(
      task.copyWith(title: _cleanTitle(title), notes: _cleanNotes(notes)),
    );
    return _plan(record);
  }

  @override
  Future<DayPlan> deleteTask(String taskId) async {
    final task = await _requireTask(taskId);
    var record = await _requireRecord(task.dateKey);
    _requireStructureEditable(record);
    await _dailyTasks.delete(task.id);
    final templateId = task.templateId;
    if (templateId != null) {
      record = record.withRemovedTemplate(templateId);
      await _records.save(record);
    }
    return _plan(record);
  }

  @override
  Future<DayPlan> startDay(String dateKey) async {
    final record = await _requireRecord(dateKey);
    switch (record.status) {
      case DayStatus.finished:
        throw const DayWorkflowException(DayWorkflowError.dayAlreadyFinished);
      case DayStatus.active:
        throw const DayWorkflowException(DayWorkflowError.dayAlreadyStarted);
      case DayStatus.planning:
        break;
    }
    final tasks = await _dailyTasks.getByDate(dateKey);
    if (tasks.isEmpty) {
      throw const DayWorkflowException(DayWorkflowError.noTasks);
    }
    final started = record.start(_clock());
    await _records.save(started);
    return DayPlan(record: started, tasks: tasks);
  }

  @override
  Future<DayPlan> setTaskCompleted(
    String taskId, {
    required bool completed,
  }) async {
    final task = await _requireTask(taskId);
    final record = await _requireRecord(task.dateKey);
    switch (record.status) {
      case DayStatus.planning:
        throw const DayWorkflowException(DayWorkflowError.dayNotStarted);
      case DayStatus.finished:
        throw const DayWorkflowException(DayWorkflowError.dayAlreadyFinished);
      case DayStatus.active:
        break;
    }
    if (task.isCompleted != completed) {
      await _dailyTasks.save(
        completed ? task.markCompleted(_clock()) : task.markPending(),
      );
    }
    return _plan(record);
  }

  @override
  Future<DayPlan> finishDay(String dateKey) async {
    final record = await _requireRecord(dateKey);
    switch (record.status) {
      case DayStatus.planning:
        throw const DayWorkflowException(DayWorkflowError.dayNotStarted);
      case DayStatus.finished:
        throw const DayWorkflowException(DayWorkflowError.dayAlreadyFinished);
      case DayStatus.active:
        break;
    }
    final finished = await _finish(record);
    return _plan(finished);
  }

  Future<void> _generateInto(DailyRecord record) async {
    final templates = await _recurringTasks.getAll();
    final existing = await _dailyTasks.getByDate(record.dateKey);
    final generated = _generator.generate(
      templates: templates,
      dateKey: record.dateKey,
      existingTasks: existing,
      now: _clock(),
      excludedTemplateIds: record.removedTemplateIds.toSet(),
    );
    if (generated.isNotEmpty) await _dailyTasks.saveAll(generated);
  }

  Future<void> _finishStaleDays(String todayKey) async {
    final stale = await _records.getUnfinishedBefore(todayKey);
    for (final record in stale) {
      await _finish(record);
    }
  }

  Future<DailyRecord> _finish(DailyRecord record) async {
    final finished = record.finish(_clock());
    await _records.save(finished);
    return finished;
  }

  Future<DayPlan> _plan(DailyRecord record) async {
    return DayPlan(
      record: record,
      tasks: await _dailyTasks.getByDate(record.dateKey),
    );
  }

  Future<DailyRecord> _requireRecord(String dateKey) async {
    final record = await _records.getByDate(dateKey);
    if (record == null) {
      throw const DayWorkflowException(DayWorkflowError.dayNotFound);
    }
    return record;
  }

  Future<DailyTask> _requireTask(String taskId) async {
    final task = await _dailyTasks.getById(taskId);
    if (task == null) {
      throw const DayWorkflowException(DayWorkflowError.taskNotFound);
    }
    return task;
  }

  void _requireStructureEditable(DailyRecord record) {
    if (record.status != DayStatus.planning) {
      throw const DayWorkflowException(DayWorkflowError.structureLocked);
    }
  }

  String _cleanTitle(String title) {
    final clean = title.trim();
    if (clean.isEmpty) {
      throw const DayWorkflowException(DayWorkflowError.emptyTitle);
    }
    if (clean.length > TaskLimits.titleMaxLength) {
      throw const DayWorkflowException(DayWorkflowError.titleTooLong);
    }
    return clean;
  }

  String _cleanNotes(String notes) {
    final clean = notes.trim();
    if (clean.length > TaskLimits.notesMaxLength) {
      throw const DayWorkflowException(DayWorkflowError.notesTooLong);
    }
    return clean;
  }
}
