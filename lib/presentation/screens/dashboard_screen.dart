import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/course_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_pages.dart';
import '../../data/models/course_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final CourseController controller = Get.find<CourseController>();
  int _logoTapCount = 0;
  DateTime? _lastTapTime;

  void _handleLogoTap() {
    final now = DateTime.now();
    if (_lastTapTime == null || now.difference(_lastTapTime!) < const Duration(seconds: 2)) {
      _logoTapCount++;
    } else {
      _logoTapCount = 1;
    }
    _lastTapTime = now;

    if (_logoTapCount >= 5) {
      _logoTapCount = 0;
      Get.toNamed(Routes.adminLogin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Mathematics', 'Science', 'English', 'ICT', 'General Knowledge'];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner & Logo (Tap for Hidden Admin)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back,',
                        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                      ),
                      const Text(
                        'Student User',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _handleLogoTap,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.school, color: Colors.white, size: 28),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Glassmorphic Progress Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Overall Learning Progress',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Obx(() {
                          final total = controller.courses.length;
                          final completed = controller.courses.where((c) => c.progress >= 1.0).length;
                          return Text(
                            '$completed / $total Courses Completed',
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          );
                        }),
                        const Icon(Icons.stars, color: Colors.amber, size: 28),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Categories Header
              const Text(
                'Course Categories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        label: Text(cat),
                        backgroundColor: Colors.grey.shade100,
                        labelStyle: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onPressed: () {
                          controller.setSelectedCategory(cat);
                          // Navigate to course tab by popping or updating parent navigation state
                          // Here we can find if parent navigates, but we can also set filter and show list
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),

              // Continue Learning
              const Text(
                'Continue Learning',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Obx(() {
                final activeCourses = controller.courses.where((c) => c.progress > 0 && c.progress < 1.0).toList();
                if (activeCourses.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Icon(Icons.menu_book, size: 48, color: Colors.grey),
                          const SizedBox(height: 8),
                          const Text('No courses in progress', style: TextStyle(fontWeight: FontWeight.bold)),
                          TextButton(
                            onPressed: () {
                              controller.setSelectedCategory('All');
                            },
                            child: const Text('Browse Courses'),
                          )
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activeCourses.length,
                  itemBuilder: (context, index) {
                    final course = activeCourses[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        onTap: () => Get.toNamed(Routes.courseDetails, arguments: course),
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          child: const Icon(Icons.play_circle_fill, color: AppTheme.primaryColor),
                        ),
                        title: Text(course.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(course.category, style: TextStyle(color: Colors.grey.shade600)),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: course.progress,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                            ),
                          ],
                        ),
                        trailing: Text('${(course.progress * 100).toInt()}%'),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
