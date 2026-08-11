import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'bootstrap.dart';

Future<void> main() async {
  final container = ProviderContainer();
  await bootstrap(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const TodayApp(),
    ),
  );
}
