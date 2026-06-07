import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/course_controller.dart';
import '../../core/database/database_helper.dart';
import '../../core/theme/app_theme.dart';

class QuizQuestion {
  final String text;
  final List<String> options;
  final int correctOptionIndex;

  QuizQuestion({
    required this.text,
    required this.options,
    required this.correctOptionIndex,
  });
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final String courseId;
  late final String lessonId;

  final List<QuizQuestion> _questions = [
    QuizQuestion(
      text: 'What is the main value represented by "x" in: 3x - 5 = 10?',
      options: ['3', '5', '10', '15'],
      correctOptionIndex: 1,
    ),
    QuizQuestion(
      text: 'Which organelle is responsible for photosynthesis in plants?',
      options: ['Mitochondria', 'Chloroplast', 'Nucleus', 'Ribosome'],
      correctOptionIndex: 1,
    ),
    QuizQuestion(
      text: 'Which of the following is an input device in computer networking?',
      options: ['Keyboard', 'Monitor', 'Speaker', 'Printer'],
      correctOptionIndex: 0,
    ),
  ];

  int _currentIndex = 0;
  int? _selectedAnswer;
  late final List<int?> _answers;

  Timer? _timer;
  int _secondsRemaining = 90; // 1.5 minutes
  bool _quizSubmitted = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    courseId = args['courseId'] as String;
    lessonId = args['lessonId'] as String;
    _answers = List.filled(_questions.length, null);

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _submitQuiz();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _submitQuiz() {
    if (_quizSubmitted) return;
    _timer?.cancel();
    
    int score = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctOptionIndex) {
        score++;
      }
    }

    setState(() {
      _quizSubmitted = true;
    });

    // Save results in Db
    DatabaseHelper.saveQuizResult(lessonId, score, _questions.length);
    
    // Complete lesson in state
    final controller = Get.find<CourseController>();
    controller.completeLesson(courseId, lessonId);

    // Show score overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Quiz Completed', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'Your Score: $score / ${_questions.length}\n'
          'Percentage: ${((score / _questions.length) * 100).toInt()}%',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Get.close(2); // close dialog and go back to outline
            },
            child: const Text('Return to Course'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Assessment'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                'Timer: $_secondsRemaining s',
                style: TextStyle(
                  color: _secondsRemaining < 20 ? Colors.red : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress tracker
            LinearProgressIndicator(
              value: (_currentIndex + 1) / _questions.length,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
              style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              question.text,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // MCQ Options
            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  final option = question.options[index];
                  final isSelected = _answers[_currentIndex] == index;
                  return Card(
                    color: isSelected ? AppTheme.primaryColor.withOpacity(0.15) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: () {
                        setState(() {
                          _answers[_currentIndex] = index;
                        });
                      },
                      leading: Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: isSelected ? AppTheme.primaryColor : Colors.grey,
                      ),
                      title: Text(
                        option,
                        style: TextStyle(
                          color: isSelected ? AppTheme.primaryColor : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Navigation buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentIndex > 0)
                  OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _currentIndex--;
                      });
                    },
                    child: const Text('Previous'),
                  )
                else
                  const SizedBox(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (_currentIndex < _questions.length - 1) {
                      setState(() {
                        _currentIndex++;
                      });
                    } else {
                      _submitQuiz();
                    }
                  },
                  child: Text(_currentIndex < _questions.length - 1 ? 'Next' : 'Submit Quiz'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
