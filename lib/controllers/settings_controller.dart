import '../models/app_settings.dart';

class SettingsController {
  AppSettings value = AppSettings();

  /// Applies an in-memory change. Persist via AppController.
  void update(void Function(AppSettings settings) change) => change(value);
}
