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

class Certification {
  final String certificationId;
  final String title;
  final String code;
  final String version;
  final String description;
  final List<CertSection> sections;

  const Certification({
    required this.certificationId,
    required this.title,
    required this.code,
    required this.version,
    required this.description,
    required this.sections,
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
    );
  }

  /// Total lessons across all sections.
  int get lessonCount =>
      sections.fold(0, (sum, s) => sum + s.lessonIds.length);
}
