import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/routes/app_router.dart';

void main() {
  runApp(
    MultiProvider(
      // Register app-wide ChangeNotifierProviders here. State used by a single
      // screen should be provided at that screen's route instead.
      providers: [
        Provider<GoRouter>(
          create: (_) => createAppRouter(),
          dispose: (_, router) => router.dispose(),
        ),
      ],
      child: const HavenKeyApp(),
    ),
  );
}
