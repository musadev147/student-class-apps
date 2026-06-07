class LessonModel {
  final String id;
  final String title;
  final String type; // 'video' or 'pdf'
  final String assetUrl;
  final String duration;
  bool isCompleted;
  bool isBookmarked;

  LessonModel({
    required this.id,
    required this.title,
    required this.type,
    required this.assetUrl,
    required this.duration,
    this.isCompleted = false,
    this.isBookmarked = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'assetUrl': assetUrl,
        'duration': duration,
        'isCompleted': isCompleted,
        'isBookmarked': isBookmarked,
      };

  factory LessonModel.fromJson(Map<String, dynamic> json) => LessonModel(
        id: json['id'] as String,
        title: json['title'] as String,
        type: json['type'] as String,
        assetUrl: json['assetUrl'] as String,
        duration: json['duration'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
        isBookmarked: json['isBookmarked'] as bool? ?? false,
      );
}

class CourseModel {
  final String id;
  final String title;
  final String category;
  final String description;
  final String thumbnail;
  final List<LessonModel> lessons;

  CourseModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.thumbnail,
    required this.lessons,
  });

  double get progress {
    if (lessons.isEmpty) return 0.0;
    final completedCount = lessons.where((lesson) => lesson.isCompleted).length;
    return completedCount / lessons.length;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'description': description,
        'thumbnail': thumbnail,
        'lessons': lessons.map((l) => l.toJson()).toList(),
      };

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        description: json['description'] as String,
        thumbnail: json['thumbnail'] as String,
        lessons: (json['lessons'] as List).map((l) => LessonModel.fromJson(l as Map<String, dynamic>)).toList(),
      );

  static List<CourseModel> getMockCourses() {
    return [
      CourseModel(
        id: 'math_101',
        title: 'Introduction to Algebra',
        category: 'Mathematics',
        description: 'Master the fundamentals of equations, variables, and solving linear expressions.',
        thumbnail: 'math_thumb',
        lessons: [
          LessonModel(
            id: 'math_l1',
            title: 'Variables and Expressions',
            type: 'video',
            assetUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
            duration: '10:15',
          ),
          LessonModel(
            id: 'math_l2',
            title: 'Solving Linear Equations',
            type: 'pdf',
            assetUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
            duration: '15 mins read',
          ),
          LessonModel(
            id: 'math_l3',
            title: 'Algebra Quiz',
            type: 'quiz',
            assetUrl: 'quiz_algebra',
            duration: '5 MCQ Questions',
          ),
        ],
      ),
      CourseModel(
        id: 'sci_101',
        title: 'Understanding Photosynthesis',
        category: 'Science',
        description: 'Explore how plants convert light energy into chemical energy through cellular mechanisms.',
        thumbnail: 'science_thumb',
        lessons: [
          LessonModel(
            id: 'sci_l1',
            title: 'Light and Dark Reactions',
            type: 'video',
            assetUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
            duration: '08:45',
          ),
          LessonModel(
            id: 'sci_l2',
            title: 'Chloroplast Structure',
            type: 'pdf',
            assetUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
            duration: '10 mins read',
          ),
        ],
      ),
      CourseModel(
        id: 'eng_101',
        title: 'Mastering English Grammar',
        category: 'English',
        description: 'Improve your writing and speaking skills by understanding verb tenses and clause syntax.',
        thumbnail: 'english_thumb',
        lessons: [
          LessonModel(
            id: 'eng_l1',
            title: 'Active vs Passive Voice',
            type: 'video',
            assetUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
            duration: '12:30',
          ),
          LessonModel(
            id: 'eng_l2',
            title: 'Advanced Clauses Guide',
            type: 'pdf',
            assetUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
            duration: '12 mins read',
          ),
        ],
      ),
      CourseModel(
        id: 'ict_101',
        title: 'Basics of Computer Networking',
        category: 'ICT',
        description: 'Learn how IP addresses, switches, routers, and networks form the global internet infrastructure.',
        thumbnail: 'ict_thumb',
        lessons: [
          LessonModel(
            id: 'ict_l1',
            title: 'Understanding IP Addresses',
            type: 'video',
            assetUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
            duration: '14:20',
          ),
          LessonModel(
            id: 'ict_l2',
            title: 'Network OSI Model Explained',
            type: 'pdf',
            assetUrl: 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
            duration: '20 mins read',
          ),
        ],
      ),
      CourseModel(
        id: 'gk_101',
        title: 'Wonders of the Solar System',
        category: 'General Knowledge',
        description: 'Take a journey across the planets, moons, asteroids, and stars in our stellar neighborhood.',
        thumbnail: 'gk_thumb',
        lessons: [
          LessonModel(
            id: 'gk_l1',
            title: 'The Rocky Planets',
            type: 'video',
            assetUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4',
            duration: '09:50',
          ),
        ],
      ),
    ];
  }
}
