import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/certification.dart';
import '../models/flashcard.dart';
import '../models/lesson.dart';
import '../models/question.dart';
import '../models/scenario.dart';

/// Content Engine: loads module-based JSON from bundled assets and exposes it
/// as typed models. Adding a new certification (AZ-104, etc.) only requires a
/// new asset folder + id — no engine changes. See PRD §27, §34.
class ContentRepository {
  ContentRepository({this.certificationId = 'az-900'});

  final String certificationId;

  String get _basePath =>
      'assets/data/certifications/${certificationId.replaceAll('-', '_')}';

  Certification? _certification;
  final Map<String, Lesson> _lessons = {};
  final Map<String, Question> _questions = {};
  final Map<String, Flashcard> _flashcards = {};
  final Map<String, Scenario> _scenarios = {};
  final Map<String, String> _lessonOfQuestion = {};
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;

    final certJson = await _readJson('certification.json');
    _certification = Certification.fromJson(certJson);

    final lessonsJson = await _readJson('lessons.json');
    for (final e in (lessonsJson['lessons'] as List<dynamic>)) {
      final lesson = Lesson.fromJson(e as Map<String, dynamic>);
      _lessons[lesson.id] = lesson;
    }

    final questionsJson = await _readJson('questions.json');
    for (final e in (questionsJson['questions'] as List<dynamic>)) {
      final q = Question.fromJson(e as Map<String, dynamic>);
      _questions[q.id] = q;
    }

    for (final lesson in _lessons.values) {
      for (final qid in lesson.quizIds) {
        _lessonOfQuestion[qid] = lesson.id;
      }
    }

    final flashJson = await _readJson('flashcards.json');
    for (final e in (flashJson['flashcards'] as List<dynamic>)) {
      final fc = Flashcard.fromJson(e as Map<String, dynamic>);
      _flashcards[fc.id] = fc;
    }

    final scenarioJson = await _readJson('scenarios.json');
    for (final e in (scenarioJson['scenarios'] as List<dynamic>)) {
      final sc = Scenario.fromJson(e as Map<String, dynamic>);
      _scenarios[sc.id] = sc;
    }

    _loaded = true;
  }

  Future<Map<String, dynamic>> _readJson(String file) async {
    final raw = await rootBundle.loadString('$_basePath/$file');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Certification get certification {
    final c = _certification;
    if (c == null) {
      throw StateError('ContentRepository.load() must be called first');
    }
    return c;
  }

  Lesson? lesson(String id) => _lessons[id];
  List<Lesson> lessonsForSection(String sectionId) =>
      _lessons.values.where((l) => l.sectionId == sectionId).toList();
  List<Lesson> get allLessons => _lessons.values.toList();

  Question? question(String id) => _questions[id];
  List<Question> questionsForLesson(Lesson lesson) =>
      lesson.quizIds.map((id) => _questions[id]).whereType<Question>().toList();

  /// Single-choice questions of [lesson], for the classic lesson quiz.
  List<Question> singleChoiceQuestionsForLesson(Lesson lesson) =>
      questionsForLesson(lesson).where((q) => q.isSingle).toList();
  List<Question> get allQuestions => _questions.values.toList();

  /// Single-choice questions only, for screens that render one answer
  /// (feed, battle, boss fight, lesson quiz).
  List<Question> get singleChoiceQuestions =>
      _questions.values.where((q) => q.isSingle).toList();

  /// Lesson whose quiz contains question [questionId].
  String? lessonIdOfQuestion(String questionId) =>
      _lessonOfQuestion[questionId];

  Flashcard? flashcard(String id) => _flashcards[id];
  List<Flashcard> get allFlashcards => _flashcards.values.toList();

  Scenario? scenario(String id) => _scenarios[id];
  List<Scenario> get allScenarios => _scenarios.values.toList();
}
