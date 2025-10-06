import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DifficultyLevel { easy, medium, hard }
enum ThemeMode { light, dark, system }
enum GameSpeed { slow, normal, fast }

class SettingsProvider with ChangeNotifier {
  SharedPreferences? _prefs;
  
  SettingsProvider() {
    _initPrefs();
  }
  
  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    notifyListeners();
  }
  
  // Tutorial
  bool get hasSeenTutorial => _prefs?.getBool('hasSeenTutorial') ?? false;
  
  Future<void> setHasSeenTutorial(bool value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setBool('hasSeenTutorial', value);
    notifyListeners();
  }
  
  // Sound Settings
  bool get soundEnabled => _prefs?.getBool('soundEnabled') ?? true;
  
  Future<void> setSoundEnabled(bool value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setBool('soundEnabled', value);
    notifyListeners();
  }
  
  double get soundVolume => _prefs?.getDouble('soundVolume') ?? 0.8;
  
  Future<void> setSoundVolume(double value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setDouble('soundVolume', value);
    notifyListeners();
  }
  
  // Haptic Settings
  bool get hapticsEnabled => _prefs?.getBool('hapticsEnabled') ?? true;
  
  Future<void> setHapticsEnabled(bool value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setBool('hapticsEnabled', value);
    notifyListeners();
  }
  
  // Notifications
  bool get notificationsEnabled => _prefs?.getBool('notificationsEnabled') ?? true;
  
  Future<void> setNotificationsEnabled(bool value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setBool('notificationsEnabled', value);
    notifyListeners();
  }
  
  // Game Settings
  DifficultyLevel get defaultDifficulty {
    final value = _prefs?.getString('defaultDifficulty') ?? 'medium';
    return DifficultyLevel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DifficultyLevel.medium,
    );
  }
  
  Future<void> setDefaultDifficulty(DifficultyLevel value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setString('defaultDifficulty', value.name);
    notifyListeners();
  }
  
  GameSpeed get gameSpeed {
    final value = _prefs?.getString('gameSpeed') ?? 'normal';
    return GameSpeed.values.firstWhere(
      (e) => e.name == value,
      orElse: () => GameSpeed.normal,
    );
  }
  
  Future<void> setGameSpeed(GameSpeed value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setString('gameSpeed', value.name);
    notifyListeners();
  }
  
  bool get autoSaveEnabled => _prefs?.getBool('autoSaveEnabled') ?? true;
  
  Future<void> setAutoSaveEnabled(bool value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setBool('autoSaveEnabled', value);
    notifyListeners();
  }
  
  // Appearance
  bool get animationsEnabled => _prefs?.getBool('animationsEnabled') ?? true;
  
  Future<void> setAnimationsEnabled(bool value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setBool('animationsEnabled', value);
    notifyListeners();
  }
  
  bool get showTooltips => _prefs?.getBool('showTooltips') ?? true;
  
  Future<void> setShowTooltips(bool value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setBool('showTooltips', value);
    notifyListeners();
  }
  
  // Player Profile
  String get playerName => _prefs?.getString('playerName') ?? 'Player';
  
  Future<void> setPlayerName(String value) async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.setString('playerName', value);
    notifyListeners();
  }
  
  // Data Management
  Future<void> resetAllSettings() async {
    if (_prefs == null) await _initPrefs();
    await _prefs!.clear();
    notifyListeners();
  }
  
  Future<void> exportSettings() async {
    // This could be implemented to export settings to a file
    // For now, we'll just trigger a notification
    notifyListeners();
  }
  
  Future<void> importSettings() async {
    // This could be implemented to import settings from a file
    notifyListeners();
  }
}
