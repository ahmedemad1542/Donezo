import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/features/settings/repository/settings_repository.dart';
import 'package:daily_tasks/features/settings/states/theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(SettingsRepository repository)
      : _repository = repository,
        super(ThemeState(themeMode: repository.themeMode));

  final SettingsRepository _repository;

  Future<void> setThemeMode(ThemeMode mode) async {
    final previous = state;
    if (mode == previous.themeMode) return;
    emit(ThemeState(themeMode: mode));
    try {
      await _repository.saveThemeMode(mode);
    } on Object {
      if (!isClosed) emit(previous);
    }
  }
}
