
import 'package:flutter/material.dart';
import 'package:daily_tasks/core/bootstrap/splash_view.dart';
import 'package:daily_tasks/core/bootstrap/startup_error_view.dart';
import 'package:daily_tasks/core/theme/app_theme.dart';

enum _BootstrapStatus { loading, ready, failed }

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({
    super.key,
    required this.initialize,
    required this.appBuilder,
    this.minimumSplash = const Duration(milliseconds: 2800),
  });

  final Future<void> Function() initialize;
  final WidgetBuilder appBuilder;
  final Duration minimumSplash;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  _BootstrapStatus _status = _BootstrapStatus.loading;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    try {
      await Future.wait<void>([
        widget.initialize(),
        Future<void>.delayed(widget.minimumSplash),
      ]);

      _update(_BootstrapStatus.ready);
    } on Object {
      _update(_BootstrapStatus.failed);
    }
  }

  void _update(_BootstrapStatus status) {
    if (mounted) {
      setState(() => _status = status);
    }
  }

  void _retry() {
    setState(() => _status = _BootstrapStatus.loading);
    _run();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: switch (_status) {
          _BootstrapStatus.loading => const SplashView(
              key: ValueKey<String>('splash'),
            ),
          _BootstrapStatus.failed => StartupErrorView(
              key: const ValueKey<String>('error'),
              onRetry: _retry,
            ),
          _BootstrapStatus.ready => Builder(
              key: const ValueKey<String>('app'),
              builder: widget.appBuilder,
            ),
        },
      ),
    );
  }
}
