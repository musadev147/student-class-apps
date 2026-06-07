import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/course_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_pages.dart';
import '../../data/models/course_model.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CourseController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Downloads'),
      ),
      body: Obx(() {
        final downloadedIds = controller.downloadedFiles.keys.toList();
        
        if (downloadedIds.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.download_for_offline_outlined, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  'No offline content downloaded.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Open a course details page to download.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: downloadedIds.length,
          itemBuilder: (context, index) {
            final id = downloadedIds[index];
            final localPath = controller.downloadedFiles[id]!;
            
            // Re-match to find lesson detail
            LessonModel? matchedLesson;
            String? matchedCourseId;
            for (var course in controller.courses) {
              for (var lesson in course.lessons) {
                if (lesson.id == id) {
                  matchedLesson = lesson;
                  matchedCourseId = course.id;
                  break;
                }
              }
            }

            if (matchedLesson == null) return const SizedBox();

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                onTap: () {
                  Get.toNamed(Routes.lessonPlayer, arguments: {
                    'courseId': matchedCourseId,
                    'lesson': matchedLesson,
                  });
                },
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: Icon(
                    matchedLesson.type == 'video' ? Icons.play_arrow : Icons.description,
                    color: AppTheme.primaryColor,
                  ),
                ),
                title: Text(matchedLesson.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text(
                  'Secure Local Storage • No Share Allowed',
                  style: TextStyle(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.w500),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () {
                    Get.defaultDialog(
                      title: 'Delete Download',
                      middleText: 'Are you sure you want to remove this course resource offline?',
                      onConfirm: () {
                        controller.deleteDownload(id);
                        Get.back();
                      },
                      onCancel: () {},
                    );
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
