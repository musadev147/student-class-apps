import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../controllers/course_controller.dart';
import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _deviceModel = 'Loading...';
  String _androidVersion = 'Loading...';
  String _appVersion = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadSystemInfo();
  }

  Future<void> _loadSystemInfo() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    
    try {
      final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      setState(() {
        _deviceModel = androidInfo.model;
        _androidVersion = androidInfo.version.release;
        _appVersion = packageInfo.version;
      });
    } catch (e) {
      setState(() {
        _deviceModel = 'Unknown Device';
        _androidVersion = 'N/A';
        _appVersion = packageInfo.version;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CourseController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Student Identity Card
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    child: const Icon(Icons.person, size: 50, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Student User',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'ID: STU-9988D3',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Statistics Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Learning Statistics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(height: 24),
                    Obx(() {
                      final totalCourses = controller.courses.length;
                      final finishedCourses = controller.courses.where((c) => c.progress >= 1.0).length;
                      
                      // Calculate total lessons & completed lessons
                      int totalLessons = 0;
                      int completedLessons = 0;
                      for (var c in controller.courses) {
                        totalLessons += c.lessons.length;
                        completedLessons += c.lessons.where((l) => l.isCompleted).length;
                      }

                      return Column(
                        children: [
                          _buildStatRow('Courses Enrolled', '$totalCourses'),
                          const SizedBox(height: 12),
                          _buildStatRow('Courses Completed', '$finishedCourses'),
                          const SizedBox(height: 12),
                          _buildStatRow('Lessons Completed', '$completedLessons / $totalLessons'),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // System Device Info Card (Admin / Diagnostics use)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Secure Device Diagnostics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(height: 24),
                    _buildStatRow('Device Model', _deviceModel),
                    const SizedBox(height: 12),
                    _buildStatRow('OS Version', 'Android $_androidVersion'),
                    const SizedBox(height: 12),
                    _buildStatRow('App Version', _appVersion),
                    const SizedBox(height: 12),
                    _buildStatRow('Kiosk Restrictions', 'Restricted Mode Active', color: Colors.green),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black54)),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
