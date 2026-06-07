import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/course_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_pages.dart';
import '../../data/models/course_model.dart';

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CourseModel course = Get.arguments as CourseModel;
    final controller = Get.find<CourseController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(course.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course banner
            Container(
              height: 200,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: Center(
                child: Icon(
                  course.category == 'Mathematics' ? Icons.calculate : Icons.science,
                  size: 80,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges
                  Row(
                    children: [
                      Chip(
                        label: Text(course.category),
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        labelStyle: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                        side: BorderSide.none,
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text('${course.lessons.length} Lessons'),
                        backgroundColor: Colors.grey.shade100,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('About this Course', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    course.description,
                    style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  const Text('Course Outline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  // Lessons List
                  Obx(() {
                    // Pull fresh data from controller to capture state updates
                    final updatedCourse = controller.courses.firstWhere((c) => c.id == course.id);
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: updatedCourse.lessons.length,
                      itemBuilder: (context, index) {
                        final lesson = updatedCourse.lessons[index];
                        final isDownloaded = controller.downloadedFiles.containsKey(lesson.id);
                        final progress = controller.downloadProgress[lesson.id];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 1,
                          child: ListTile(
                            onTap: () {
                              Get.toNamed(Routes.lessonPlayer, arguments: {
                                'courseId': course.id,
                                'lesson': lesson,
                              });
                            },
                            leading: CircleAvatar(
                              backgroundColor: lesson.isCompleted ? AppTheme.accentColor.withOpacity(0.1) : Colors.grey.shade100,
                              child: Icon(
                                lesson.isCompleted ? Icons.check_circle : (lesson.type == 'video' ? Icons.play_arrow : Icons.description),
                                color: lesson.isCompleted ? AppTheme.accentColor : Colors.grey.shade700,
                              ),
                            ),
                            title: Text(
                              lesson.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: lesson.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            subtitle: Text('${lesson.type.toUpperCase()} • ${lesson.duration}'),
                            trailing: progress != null
                                ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(value: progress, strokeWidth: 3),
                                  )
                                : isDownloaded
                                    ? const Icon(Icons.download_done, color: AppTheme.accentColor)
                                    : IconButton(
                                        icon: const Icon(Icons.download, color: Colors.grey),
                                        onPressed: () => controller.downloadLessonAsset(lesson),
                                      ),
                          ),
                        );
                      },
                    );
                  }),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
