import 'content_block.dart';

class Lesson {
  final String id;
  final String certificationId;
  final String sectionId;
  final String title;
  final int estimatedMinutes;
  final List<ContentBlock> contentBlocks;
  final List<String> quizIds;
  final List<String> flashcardIds;

  const Lesson({
    required this.id,
    required this.certificationId,
    required this.sectionId,
    required this.title,
    required this.estimatedMinutes,
    required this.contentBlocks,
    required this.quizIds,
    required this.flashcardIds,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      certificationId: json['certificationId'] as String? ?? '',
      sectionId: json['sectionId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 0,
      contentBlocks: (json['contentBlocks'] as List<dynamic>? ?? [])
          .map((e) => ContentBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      quizIds: (json['quizIds'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      flashcardIds: (json['flashcardIds'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
    );
  }
}
