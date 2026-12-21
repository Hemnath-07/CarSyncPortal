import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean path-based URLs for Flutter Web (/owner, /dealer, /customer).
  usePathUrlStrategy();

  // Attempt default Firebase init if the project has been configured via
  // `flutterfire configure`. Otherwise stay gracefully in Demo/Mock mode.
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint(
      'Firebase not configured yet — running in Demo/Mock Repository mode. ($e)',
    );
  }

  runApp(
    const ProviderScope(
      child: CarSyncApp(),
    ),
  );
}
