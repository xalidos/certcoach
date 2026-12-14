import 'enums.dart';

/// One unit of lesson content. Polymorphic on [type]; only the relevant
/// fields are populated for each kind.
class ContentBlock {
  final ContentBlockType type;
  final String? text;
  final String? term;
  final String? definition;
  final String? diagramId;

  /// Asset path of a picture for [ContentBlockType.image]; [text] is its caption.
  final String? image;

  const ContentBlock({
    required this.type,
    this.text,
    this.term,
    this.definition,
    this.diagramId,
    this.image,
  });

  factory ContentBlock.fromJson(Map<String, dynamic> json) {
    return ContentBlock(
      type: contentBlockTypeFromString(json['type'] as String?),
      text: json['text'] as String?,
      term: json['term'] as String?,
      definition: json['definition'] as String?,
      diagramId: json['diagramId'] as String?,
      image: json['image'] as String?,
    );
  }
}
