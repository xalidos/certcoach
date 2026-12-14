import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:certcoach/core/models/certification.dart';
import 'package:certcoach/core/models/enums.dart';
import 'package:certcoach/core/models/lesson.dart';
import 'package:certcoach/core/models/mock_exam_result.dart';
import 'package:certcoach/core/models/progress.dart';
import 'package:certcoach/core/models/question.dart';
import 'package:certcoach/core/services/practice_engine.dart';
import 'package:flutter_test/flutter_test.dart';

Question q(String id,
        {QuestionType type = QuestionType.single,
        int correctIndex = 0,
        List<int> correctIndices = const [],
        List<bool> statementAnswers = const [],
        int options = 4}) =>
    Question(
      id: id,
      certificationId: 'cpsa-f',
      topic: 't',
      difficulty: Difficulty.easy,
      question: id,
      options: List.generate(options, (i) => 'o$i'),
      correctIndex: correctIndex,
      explanation: '',
      examObjective: '',
      type: type,
      correctIndices: correctIndices,
      statementAnswers: statementAnswers,
    );

Lesson lesson(String id, String section, List<String> quizIds) => Lesson(
      id: id,
      certificationId: 'cpsa-f',
      sectionId: section,
      title: id,
      estimatedMinutes: 1,
      contentBlocks: const [],
      quizIds: quizIds,
      flashcardIds: const [],
    );

QuizResult r(String id, double score) => QuizResult(
      quizId: id,
      topic: 't',
      selectedIndex: -1,
      isCorrect: score >= 1,
      answeredAt: '',
      score: score,
    );

void main() {
  group('scoring', () {
    test('A is all or nothing', () {
      final a = q('a', correctIndex: 2);
      expect(a.score(const QuestionAnswer(selected: {2})), 1);
      expect(a.score(const QuestionAnswer(selected: {1})), 0);
      expect(a.score(const QuestionAnswer()), 0);
    });

    test('P gives partial credit and subtracts wrong picks, never below 0', () {
      final p = q('p',
          type: QuestionType.multi, correctIndices: [0, 2], options: 5);
      expect(p.score(const QuestionAnswer(selected: {0, 2})), 1);
      expect(p.score(const QuestionAnswer(selected: {0})), 0.5);
      expect(p.score(const QuestionAnswer(selected: {0, 1})), 0);
      expect(p.score(const QuestionAnswer(selected: {1, 3})), 0);
      expect(p.isFullyCorrect(const QuestionAnswer(selected: {0, 2})), true);
      expect(p.expectedPicks, 2);
    });

    test('K counts each statement, unanswered is 0, never below 0', () {
      final k = q('k',
          type: QuestionType.kprim,
          statementAnswers: [true, false, true, false]);
      expect(
          k.score(const QuestionAnswer(
              verdicts: {0: true, 1: false, 2: true, 3: false})),
          1);
      expect(
          k.score(const QuestionAnswer(verdicts: {0: true, 1: false})), 0.5);
      expect(
          k.score(const QuestionAnswer(verdicts: {0: true, 1: true})), 0);
      expect(
          k.score(const QuestionAnswer(
              verdicts: {0: false, 1: true, 2: false, 3: true})),
          0);
    });

    test('JSON type codes A/P/K are parsed', () {
      final p = Question.fromJson({
        'id': 'x',
        'type': 'P',
        'options': ['a', 'b', 'c'],
        'correctIndices': [0, 1],
        'points': 2,
        'learningGoal': 'LG 01-01',
      });
      expect(p.type, QuestionType.multi);
      expect(p.points, 2);
      expect(p.learningGoal, 'LG 01-01');
      final k = Question.fromJson({
        'id': 'y',
        'type': 'K',
        'options': ['a', 'b'],
        'statementAnswers': [true, false],
      });
      expect(k.type, QuestionType.kprim);
      expect(Question.fromJson({'id': 'z'}).type, QuestionType.single);
    });
  });

  group('practice pool', () {
    const engine = PracticeEngine();
    final questions = {for (final id in ['a1', 'a2', 'b1', 'c1']) id: q(id)};
    final lessons = [
      lesson('la', 's1', ['a1', 'a2']),
      lesson('lb', 's1', ['b1']),
      lesson('lc', 's2', ['c1']),
    ];

    List<String> ids(PracticeFilter f, UserProgress p) => engine
        .pool(
            lessons: lessons,
            lookup: (id) => questions[id],
            progress: p,
            filter: f)
        .map((e) => e.id)
        .toList();

    test('only covered lessons are used', () {
      const p = UserProgress(completedLessons: {'la', 'lc'});
      expect(ids(const PracticeFilter(PracticeScope.covered), p),
          unorderedEquals(['a1', 'a2', 'c1']));
      expect(ids(const PracticeFilter(PracticeScope.covered),
          const UserProgress()), isEmpty);
    });

    test('section scope keeps covered lessons of that section', () {
      const p = UserProgress(completedLessons: {'la', 'lc'});
      expect(ids(const PracticeFilter(PracticeScope.section, 's1'), p),
          unorderedEquals(['a1', 'a2']));
    });

    test('lesson scope works even if the lesson is not marked done', () {
      expect(ids(const PracticeFilter(PracticeScope.lesson, 'lb'),
          const UserProgress()), ['b1']);
    });

    test('mistakes = latest answer not fully correct, covered lessons only',
        () {
      final p = UserProgress(
        completedLessons: const {'la', 'lb'},
        quizResults: [
          r('a1', 0),
          r('a1', 1), // fixed later
          r('a2', 0.5), // partial counts as a mistake
          r('b1', 0),
          r('c1', 0), // lesson not covered
        ],
      );
      expect(ids(const PracticeFilter(PracticeScope.mistakes), p),
          unorderedEquals(['a2', 'b1']));
    });
  });

  group('repetition', () {
    const engine = PracticeEngine();

    test('weights: wrong > unseen > correct, decaying with streak', () {
      final p = UserProgress(quizResults: [
        r('w', 1),
        r('w', 0),
        r('c1', 1),
        r('c3', 1),
        r('c3', 1),
        r('c3', 1),
      ]);
      expect(engine.weight('w', p), PracticeEngine.wrongWeight);
      expect(engine.weight('new', p), PracticeEngine.unseenWeight);
      expect(engine.weight('c1', p), 1);
      expect(engine.weight('c3', p), closeTo(1 / 3, 1e-9));
    });

    test('pick returns distinct questions and respects count', () {
      final pool = [for (var i = 0; i < 30; i++) q('q$i')];
      final picked = engine.pick(
          pool: pool,
          progress: const UserProgress(),
          count: 10,
          random: Random(1));
      expect(picked.length, 10);
      expect(picked.map((e) => e.id).toSet().length, 10);
      final all = engine.pick(
          pool: pool.take(5).toList(),
          progress: const UserProgress(),
          count: 10,
          random: Random(1));
      expect(all.length, 5);
    });

    test('wrong questions are picked more often than mastered ones', () {
      final pool = [q('wrong'), q('mastered')];
      final p = UserProgress(quizResults: [
        r('wrong', 0),
        for (var i = 0; i < 5; i++) r('mastered', 1),
      ]);
      final rnd = Random(7);
      var wrongFirst = 0;
      for (var i = 0; i < 1000; i++) {
        final pick =
            engine.pick(pool: pool, progress: p, count: 1, random: rnd);
        if (pick.single.id == 'wrong') wrongFirst++;
      }
      // weight 6 vs 0.2 -> about 97% of the time.
      expect(wrongFirst, greaterThan(900));
    });

    test('present shuffles option order as a permutation', () {
      final presented =
          engine.present([q('x', options: 5)], random: Random(3)).single;
      expect(presented.order.toSet(), {0, 1, 2, 3, 4});
    });
  });

  group('mock exam', () {
    const engine = PracticeEngine();

    test('mockSelection spreads questions by section share', () {
      final pool = [
        for (var i = 0; i < 30; i++) q('a$i'),
        for (var i = 0; i < 10; i++) q('b$i'),
      ];
      final picked = engine.mockSelection(
        pool: pool,
        sectionOf: (x) => x.id.startsWith('a') ? 'A' : 'B',
        count: 8,
        random: Random(2),
      );
      expect(picked.length, 8);
      expect(picked.where((x) => x.id.startsWith('a')).length, 6);
      expect(picked.where((x) => x.id.startsWith('b')).length, 2);
    });

    test('mockSelection with count 0 returns the whole pool', () {
      final pool = [for (var i = 0; i < 7; i++) q('q$i')];
      expect(
          engine
              .mockSelection(pool: pool, sectionOf: (_) => 'x', count: 0)
              .length,
          7);
    });

    test('exam time scales when fewer questions exist', () {
      const cfg = ExamConfig(
          questionCount: 40, durationMinutes: 75, passThreshold: 0.6);
      expect(engine.examSeconds(cfg, 40), 75 * 60);
      expect(engine.examSeconds(cfg, 20), 75 * 30);
      expect(engine.examSeconds(const ExamConfig(), 10), 600);
    });

    test('pass threshold comes from the exam config', () {
      const r = MockExamResult(
        examId: 'm',
        score: 25,
        totalQuestions: 40,
        startedAt: '',
        finishedAt: '',
        topicBreakdown: {},
        earnedPoints: 26,
        maxPoints: 40,
        passThreshold: 0.6,
      );
      expect(r.accuracy, closeTo(0.65, 1e-9));
      expect(r.passed, true);
      const old = MockExamResult(
        examId: 'm',
        score: 13,
        totalQuestions: 20,
        startedAt: '',
        finishedAt: '',
        topicBreakdown: {},
      );
      expect(old.passed, false); // 65% < default 70%
    });
  });

  group('CPSA-F content', () {
    final base = 'assets/data/certifications/cpsa_f';
    Map<String, dynamic> read(String f) =>
        jsonDecode(File('$base/$f').readAsStringSync())
            as Map<String, dynamic>;

    test('every lesson question exists and is well-formed', () {
      final cert = Certification.fromJson(read('certification.json'));
      final lessons = (read('lessons.json')['lessons'] as List)
          .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
          .toList();
      final questions = {
        for (final e in read('questions.json')['questions'] as List)
          (e as Map<String, dynamic>)['id'] as String:
              Question.fromJson(e)
      };
      expect(cert.gamification, false);
      expect(cert.exam.questionCount, 40);
      expect(cert.exam.passThreshold, 0.6);
      final lessonIds = lessons.map((l) => l.id).toSet();
      for (final s in cert.sections) {
        for (final id in s.lessonIds) {
          expect(lessonIds, contains(id));
        }
      }
      for (final l in lessons) {
        expect(l.quizIds, isNotEmpty);
        for (final id in l.quizIds) {
          final question = questions[id];
          expect(question, isNotNull, reason: id);
          expect(question!.learningGoal, isNotEmpty);
          switch (question.type) {
            case QuestionType.single:
              expect(question.correctIndex,
                  inInclusiveRange(0, question.options.length - 1));
            case QuestionType.multi:
              expect(question.correctIndices.length, greaterThan(1));
            case QuestionType.kprim:
              expect(question.statementAnswers.length,
                  question.options.length);
          }
        }
      }
    });
  });
}
