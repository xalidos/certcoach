import 'enums.dart';

class Flashcard {
  final String id;
  final String certificationId;
  final String front;
  final String back;
  final String topic;
  final Difficulty difficulty;

  const Flashcard({
    required this.id,
    required this.certificationId,
    required this.front,
    required this.back,
    required this.topic,
    required this.difficulty,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      certificationId: json['certificationId'] as String? ?? '',
      front: json['front'] as String? ?? '',
      back: json['back'] as String? ?? '',
      topic: json['topic'] as String? ?? '',
      difficulty: difficultyFromString(json['difficulty'] as String?),
    );
  }
}
