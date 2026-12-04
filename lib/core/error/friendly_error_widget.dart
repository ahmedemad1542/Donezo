import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class FriendlyErrorWidget extends StatelessWidget {
  const FriendlyErrorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Something went wrong. Please go back and try again.',
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}

void installErrorHandling() {
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const FriendlyErrorWidget();
  }
}
