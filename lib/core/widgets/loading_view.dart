import 'package:flutter/material.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: const CircularProgressIndicator(),
      ),
    );
  }
}
