import 'dart:async';

Stream<void> mergeChanges(Stream<void> first, Stream<void> second) {
  late final StreamController<void> controller;
  StreamSubscription<void>? firstSubscription;
  StreamSubscription<void>? secondSubscription;
  controller = StreamController<void>.broadcast(
    onListen: () {
      firstSubscription = first.listen((_) => controller.add(null));
      secondSubscription = second.listen((_) => controller.add(null));
    },
    onCancel: () async {
      await firstSubscription?.cancel();
      await secondSubscription?.cancel();
    },
  );
  return controller.stream;
}
