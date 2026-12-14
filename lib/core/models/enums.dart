enum Difficulty { easy, medium, hard }

Difficulty difficultyFromString(String? value) {
  switch (value) {
    case 'medium':
      return Difficulty.medium;
    case 'hard':
      return Difficulty.hard;
    default:
      return Difficulty.easy;
  }
}

extension DifficultyLabel on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }
}

/// Spaced repetition grade chosen by the user after reviewing a flashcard.
enum ReviewGrade { again, hard, good, easy }

enum ContentBlockType { text, heading, term, example, note, diagram, image, unknown }

ContentBlockType contentBlockTypeFromString(String? value) {
  switch (value) {
    case 'text':
      return ContentBlockType.text;
    case 'heading':
      return ContentBlockType.heading;
    case 'term':
      return ContentBlockType.term;
    case 'example':
      return ContentBlockType.example;
    case 'note':
      return ContentBlockType.note;
    case 'diagram':
      return ContentBlockType.diagram;
    case 'image':
      return ContentBlockType.image;
    default:
      return ContentBlockType.unknown;
  }
}
