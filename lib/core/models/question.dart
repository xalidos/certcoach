import 'enums.dart';

class Question {
  final String id;
  final String certificationId;
  final String topic;
  final Difficulty difficulty;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String examObjective;

  const Question({
    required this.id,
    required this.certificationId,
    required this.topic,
    required this.difficulty,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.examObjective,
  });

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      certificationId: json['certificationId'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      difficulty: difficultyFromString(json['difficulty'] as String?),
      question: json['question'] as String? ?? '',
      options:
          (json['options'] as List<dynamic>? ?? []).map((e) => e as String).toList(),
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String? ?? '',
      examObjective: json['examObjective'] as String? ?? '',
    );
  }
}
