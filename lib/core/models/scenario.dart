class Scenario {
  final String id;
  final String certificationId;
  final String title;
  final String scenario;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const Scenario({
    required this.id,
    required this.certificationId,
    required this.title,
    required this.scenario,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;

  factory Scenario.fromJson(Map<String, dynamic> json) {
    return Scenario(
      id: json['id'] as String,
      certificationId: json['certificationId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      scenario: json['scenario'] as String? ?? '',
      options:
          (json['options'] as List<dynamic>? ?? []).map((e) => e as String).toList(),
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}
