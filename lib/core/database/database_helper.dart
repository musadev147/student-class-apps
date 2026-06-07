import 'package:hive_flutter/hive_flutter.dart';

class DatabaseHelper {
  static const String settingsBoxName = 'settings';
  static const String progressBoxName = 'progress';
  static const String downloadsBoxName = 'downloads';
  static const String quizBoxName = 'quizzes';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(progressBoxName);
    await Hive.openBox(downloadsBoxName);
    await Hive.openBox(quizBoxName);
  }

  // --- Settings ---
  static Box get _settingsBox => Hive.box(settingsBoxName);

  static Future<void> setAdminPasswordHash(String hash) async {
    await _settingsBox.put('admin_password_hash', hash);
  }

  static String getAdminPasswordHash() {
    return _settingsBox.get('admin_password_hash', defaultValue: '') as String;
  }

  static Future<void> setKioskEnabled(bool enabled) async {
    await _settingsBox.put('kiosk_enabled', enabled);
  }

  static bool isKioskEnabled() {
    return _settingsBox.get('kiosk_enabled', defaultValue: true) as bool;
  }

  static Future<void> setUpdatePolicy(String policy) async {
    await _settingsBox.put('update_policy', policy);
  }

  static String getUpdatePolicy() {
    return _settingsBox.get('update_policy', defaultValue: 'AUTOMATIC') as String;
  }

  // --- Progress Tracking ---
  static Box get _progressBox => Hive.box(progressBoxName);

  static Future<void> saveLessonProgress(String courseId, String lessonId, double progress) async {
    await _progressBox.put('${courseId}_${lessonId}_progress', progress);
  }

  static double getLessonProgress(String courseId, String lessonId) {
    return _progressBox.get('${courseId}_${lessonId}_progress', defaultValue: 0.0) as double;
  }

  static Future<void> saveCourseCompleted(String courseId, bool completed) async {
    await _progressBox.put('${courseId}_completed', completed);
  }

  static bool isCourseCompleted(String courseId) {
    return _progressBox.get('${courseId}_completed', defaultValue: false) as bool;
  }

  // --- Downloads ---
  static Box get _downloadsBox => Hive.box(downloadsBoxName);

  static Future<void> registerDownload(String fileId, String localPath, String fileType) async {
    await _downloadsBox.put(fileId, {
      'path': localPath,
      'type': fileType,
      'downloadedAt': DateTime.now().toIso8601String(),
    });
  }

  static Map<dynamic, dynamic>? getDownloadInfo(String fileId) {
    final data = _downloadsBox.get(fileId);
    if (data is Map) return data;
    return null;
  }

  static List<String> getDownloadedFileIds() {
    return _downloadsBox.keys.map((e) => e.toString()).toList();
  }

  static Future<void> removeDownload(String fileId) async {
    await _downloadsBox.delete(fileId);
  }

  // --- Quiz Results ---
  static Box get _quizBox => Hive.box(quizBoxName);

  static Future<void> saveQuizResult(String quizId, int score, int totalQuestions) async {
    final List results = _quizBox.get(quizId, defaultValue: []) as List;
    results.add({
      'score': score,
      'total': totalQuestions,
      'date': DateTime.now().toIso8601String(),
    });
    await _quizBox.put(quizId, results);
  }

  static List getQuizHistory(String quizId) {
    return _quizBox.get(quizId, defaultValue: []) as List;
  }
}
