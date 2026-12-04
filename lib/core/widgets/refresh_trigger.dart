import 'dart:async';

import 'package:flutter/widgets.dart';

class RefreshTrigger extends StatefulWidget {
  const RefreshTrigger({
    super.key,
    required this.onRefresh,
    required this.child,
    this.now = DateTime.now,
  });

  final VoidCallback onRefresh;
  final Widget child;
  final DateTime Function() now;

  @override
  State<RefreshTrigger> createState() => _RefreshTriggerState();
}

class _RefreshTriggerState extends State<RefreshTrigger>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.onRefresh();
      _scheduleMidnightRefresh();
    }
  }

  void _scheduleMidnightRefresh() {
    _timer?.cancel();
    final now = widget.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(
      nextMidnight.difference(now) + const Duration(seconds: 1),
      () {
        widget.onRefresh();
        _scheduleMidnightRefresh();
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
