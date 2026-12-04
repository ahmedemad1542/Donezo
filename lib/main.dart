import 'package:flutter/material.dart';
import 'package:daily_tasks/app.dart';
import 'package:daily_tasks/core/bootstrap/app_bootstrap.dart';
import 'package:daily_tasks/core/di/injection.dart';
import 'package:daily_tasks/core/error/friendly_error_widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandling();
  runApp(
    AppBootstrap(
      initialize: configureDependencies,
      appBuilder: (context) => const App(),
    ),
  );
}
