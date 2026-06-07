import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../controllers/course_controller.dart';
import '../../core/services/kiosk_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/course_model.dart';
import '../../core/routes/app_pages.dart';

class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({super.key});

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  late final String courseId;
  late final LessonModel lesson;
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    // Enforce screenshot protection dynamically on entering player
    KioskService.setSecureFlags(true);

    final args = Get.arguments as Map<String, dynamic>;
    courseId = args['courseId'] as String;
    lesson = args['lesson'] as LessonModel;

    if (lesson.type == 'video') {
      _initVideoPlayer();
    }
  }

  Future<void> _initVideoPlayer() async {
    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(lesson.assetUrl))
        ..initialize().then((_) {
          setState(() {
            _isVideoInitialized = true;
          });
          _videoController!.play();
        });
    } catch (e) {
      debugPrint("Video init error: $e");
    }
  }

  @override
  void dispose() {
    // Disable screenshot protection on exit
    KioskService.setSecureFlags(false);
    _videoController?.dispose();
    super.dispose();
  }

  void _markAsCompleted() {
    final controller = Get.find<CourseController>();
    controller.completeLesson(courseId, lesson.id);
    Get.back();
    Get.snackbar(
      'Lesson Completed',
      'Progress saved successfully!',
      backgroundColor: AppTheme.accentColor.withOpacity(0.9),
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          IconButton(
            icon: Icon(lesson.isBookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () {
              setState(() {
                lesson.isBookmarked = !lesson.isBookmarked;
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          // Player Area
          if (lesson.type == 'video')
            Container(
              height: 220,
              color: Colors.black,
              child: _isVideoInitialized && _videoController != null
                  ? AspectRatio(
                      aspectRatio: _videoController!.value.aspectRatio,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          VideoPlayer(_videoController!),
                          VideoProgressIndicator(_videoController!, allowScrubbing: true),
                        ],
                      ),
                    )
                  : const Center(child: CircularProgressIndicator()),
            )
          else if (lesson.type == 'pdf')
            Expanded(
              child: Container(
                color: Colors.grey.shade100,
                padding: const EdgeInsets.all(20),
                child: ListView(
                  children: [
                    const Text(
                      'STUDY GUIDE',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      lesson.title,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 32),
                    const Text(
                      'This is the secure learning material. Screen capturing, copying, exporting, and sharing are completely blocked to protect core content. Please read the topic carefully before launching the quiz.',
                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vestibulum eu dictum lectus. Proin tristique nunc a nisi bibendum, ac mollis metus rutrum. Cras a ex sollicitudin, interdum metus ut, pulvinar arcu. Quisque varius elementum ipsum sed egestas. Pellentesque sollicitudin sapien sit amet elementum vulputate.\n\n'
                      'Integer viverra lorem ut diam convallis cursus. Ut quis nunc ut massa auctor consequat. Duis eget ex rhoncus, feugiat ligula ac, pulvinar ex. Ut egestas ex id scelerisque molestie. Quisque et ante ut lorem dictum efficitur. In sit amet feugiat ex, nec rutrum libero. Proin sed finibus ex. Aliquam sit amet feugiat tortor, at rutrum ipsum.',
                      style: TextStyle(fontSize: 16, height: 1.6),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.quiz, size: 64, color: AppTheme.primaryColor),
                    const SizedBox(height: 16),
                    Text('Ready to start the assessment?', style: TextStyle(fontSize: 18, color: Colors.grey.shade700)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      ),
                      onPressed: () {
                        Get.toNamed(Routes.quiz, arguments: {
                          'courseId': courseId,
                          'lessonId': lesson.id,
                        });
                      },
                      child: const Text('Start Quiz'),
                    ),
                  ],
                ),
              ),
            ),

          if (lesson.type != 'quiz')
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: _markAsCompleted,
                    child: const Text('Complete & Save Progress'),
                  ),
                ],
              ),
            )
        ],
      ),
    );
  }
}
