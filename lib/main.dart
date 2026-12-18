import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/database.dart';
import 'data/providers.dart';
import 'data/repositories.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();
  final entered = await SettingsRepository(database).hasEntered();
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        initiallyEnteredProvider.overrideWithValue(entered),
      ],
      child: const DastarKhawnApp(),
    ),
  );
}
