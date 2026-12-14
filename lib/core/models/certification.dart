class CertSection {
  final String id;
  final String title;
  final int order;
  final List<String> lessonIds;

  const CertSection({
    required this.id,
    required this.title,
    required this.order,
    required this.lessonIds,
  });

  factory CertSection.fromJson(Map<String, dynamic> json) {
    return CertSection(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
      lessonIds: (json['lessons'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
    );
  }
}

/// Exam simulator parameters (PRD §12). Defaults match the original AZ-900
/// behaviour: every question, one minute each, 70% to pass.
class ExamConfig {
  /// Questions per mock exam; 0 = use every question.
  final int questionCount;

  /// Total minutes; 0 = one minute per question.
  final int durationMinutes;

  /// Share of points needed to pass, 0.0 - 1.0.
  final double passThreshold;

  const ExamConfig({
    this.questionCount = 0,
    this.durationMinutes = 0,
    this.passThreshold = 0.7,
  });

  factory ExamConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ExamConfig();
    return ExamConfig(
      questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      passThreshold: (json['passThreshold'] as num?)?.toDouble() ?? 0.7,
    );
  }
}

/// One chapter of reading notes, stored as a markup file in the assets.
class NotesChapter {
  final String title;
  final String asset;

  const NotesChapter({required this.title, required this.asset});

  factory NotesChapter.fromJson(Map<String, dynamic> json) => NotesChapter(
        title: json['title'] as String? ?? '',
        asset: json['asset'] as String,
      );
}

class Certification {
  final String certificationId;
  final String title;
  final String code;
  final String version;
  final String description;
  final List<CertSection> sections;
  final ExamConfig exam;

  /// When false, game-style features (feed, battle, skill tree, career,
  /// missions, XP) are hidden and the app focuses on lessons and tests.
  final bool gamification;

  /// Optional reading notes (book chapters with pictures).
  final List<NotesChapter> notes;

  const Certification({
    required this.certificationId,
    required this.title,
    required this.code,
    required this.version,
    required this.description,
    required this.sections,
    this.exam = const ExamConfig(),
    this.gamification = true,
    this.notes = const [],
  });

  factory Certification.fromJson(Map<String, dynamic> json) {
    return Certification(
      certificationId: json['certificationId'] as String,
      title: json['title'] as String? ?? '',
      code: json['code'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      description: json['description'] as String? ?? '',
      sections: (json['sections'] as List<dynamic>? ?? [])
          .map((e) => CertSection.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order)),
      exam: ExamConfig.fromJson(json['exam'] as Map<String, dynamic>?),
      gamification: json['gamification'] as bool? ?? true,
      notes: (json['notes'] as List<dynamic>? ?? [])
          .map((e) => NotesChapter.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Total lessons across all sections.
  int get lessonCount =>
      sections.fold(0, (sum, s) => sum + s.lessonIds.length);

  /// Section that contains [lessonId], if any.
  CertSection? sectionOfLesson(String lessonId) {
    for (final s in sections) {
      if (s.lessonIds.contains(lessonId)) return s;
    }
    return null;
  }
}
