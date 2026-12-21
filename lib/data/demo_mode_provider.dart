import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Controls whether the app uses in-memory Mock repositories (true)
/// or live Firebase Auth / Cloud Firestore repositories (false).
///
/// Defaults to `true` so all three roles can be previewed immediately
/// before connecting live Firebase credentials via `flutterfire configure`.
class DemoModeNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;

  void setEnabled(bool enabled) => state = enabled;
}

final demoModeProvider =
    NotifierProvider<DemoModeNotifier, bool>(DemoModeNotifier.new);
