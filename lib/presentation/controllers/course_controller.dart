import 'dart:io';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/database/database_helper.dart';
import '../../data/models/course_model.dart';

class CourseController extends GetxController {
  var courses = <CourseModel>[].obs;
  var filteredCourses = <CourseModel>[].obs;
  var searchQuery = ''.obs;
  var selectedCategory = 'All'.obs;
  
  // Downloads tracking
  var downloadProgress = <String, double>{}.obs; // fileId -> progress (0.0 to 1.0)
  var downloadedFiles = <String, String>{}.obs; // fileId -> localPath

  @override
  void onInit() {
    super.onInit();
    loadCourses();
    loadDownloadedFiles();
  }

  void loadCourses() {
    final rawList = CourseModel.getMockCourses();
    // Load completion states from Hive
    for (var course in rawList) {
      for (var lesson in course.lessons) {
        lesson.isCompleted = DatabaseHelper.getLessonProgress(course.id, lesson.id) >= 1.0;
      }
    }
    courses.assignAll(rawList);
    applyFilter();
  }

  void loadDownloadedFiles() {
    final ids = DatabaseHelper.getDownloadedFileIds();
    final Map<String, String> downloaded = {};
    for (var id in ids) {
      final info = DatabaseHelper.getDownloadInfo(id);
      if (info != null) {
        downloaded[id] = info['path'] as String;
      }
    }
    downloadedFiles.assignAll(downloaded);
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    applyFilter();
  }

  void setSelectedCategory(String category) {
    selectedCategory.value = category;
    applyFilter();
  }

  void applyFilter() {
    var list = courses.toList();
    if (selectedCategory.value != 'All') {
      list = list.where((c) => c.category.toLowerCase() == selectedCategory.value.toLowerCase()).toList();
    }
    if (searchQuery.value.isNotEmpty) {
      list = list.where((c) => c.title.toLowerCase().contains(searchQuery.value.toLowerCase())).toList();
    }
    filteredCourses.assignAll(list);
  }

  Future<void> completeLesson(String courseId, String lessonId) async {
    final courseIndex = courses.indexWhere((c) => c.id == courseId);
    if (courseIndex != -1) {
      final lessonIndex = courses[courseIndex].lessons.indexWhere((l) => l.id == lessonId);
      if (lessonIndex != -1) {
        courses[courseIndex].lessons[lessonIndex].isCompleted = true;
        await DatabaseHelper.saveLessonProgress(courseId, lessonId, 1.0);
        
        // Update database course completion if all lessons completed
        final allCompleted = courses[courseIndex].lessons.every((l) => l.isCompleted);
        if (allCompleted) {
          await DatabaseHelper.saveCourseCompleted(courseId, true);
        }
        
        courses.refresh();
        applyFilter();
      }
    }
  }

  // Simulator for download progress
  Future<void> downloadLessonAsset(LessonModel lesson) async {
    if (downloadedFiles.containsKey(lesson.id)) return;
    
    downloadProgress[lesson.id] = 0.0;
    
    // Simulate steps of download
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 300));
      downloadProgress[lesson.id] = i / 10.0;
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      final extension = lesson.type == 'pdf' ? 'pdf' : 'mp4';
      final file = File('${dir.path}/${lesson.id}.$extension');
      
      // Write mock file bytes
      await file.writeAsString('Mock contents for ${lesson.title}');
      
      await DatabaseHelper.registerDownload(lesson.id, file.path, lesson.type);
      downloadedFiles[lesson.id] = file.path;
      downloadProgress.remove(lesson.id);
    } catch (e) {
      downloadProgress.remove(lesson.id);
      Get.snackbar('Download Error', 'Could not save asset offline: $e');
    }
  }

  Future<void> deleteDownload(String fileId) async {
    if (downloadedFiles.containsKey(fileId)) {
      final path = downloadedFiles[fileId]!;
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
      await DatabaseHelper.removeDownload(fileId);
      downloadedFiles.remove(fileId);
    }
  }
}
