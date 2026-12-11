import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

class ConfigStore {
  ConfigStore() : _preferences = SharedPreferencesAsync();

  static const _key = 'stocklogger.public_project_config.v1';
  final SharedPreferencesAsync _preferences;

  Future<AppConfig?> load() async {
    if (AppConfig.environment.validationError == null) {
      return AppConfig.environment;
    }
    final saved = AppConfig.fromJson(await _preferences.getString(_key));
    if (saved != null) return saved;
    return AppConfig.fromJson(
      await rootBundle.loadString('assets/config/project.json'),
    );
  }

  Future<void> save(AppConfig config) async {
    if (config.validationError != null) {
      throw ArgumentError(config.validationError);
    }
    await _preferences.setString(_key, jsonEncode(config.toJson()));
  }
}
