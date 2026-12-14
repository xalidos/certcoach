import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/architecture_builder/architecture_builder_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/battle/battle_screen.dart';
import '../features/bookmarks/saved_screen.dart';
import '../features/career/career_mode_screen.dart';
import '../features/courses/courses_screen.dart';
import '../features/flashcards/flashcards_screen.dart';
import '../features/home/home_screen.dart';
import '../features/learning_feed/learning_feed_screen.dart';
import '../features/lessons/lesson_detail_screen.dart';
import '../features/mock_exam/mock_exam_screen.dart';
import '../features/notes/notes_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/quiz/quiz_screen.dart';
import '../features/quiz/review_mistakes_screen.dart';
import '../features/scenario_labs/scenario_labs_screen.dart';
import '../features/skill_tree/boss_fight_screen.dart';
import '../features/skill_tree/skill_tree_screen.dart';
import '../features/shell/home_shell.dart';
import '../core/services/practice_engine.dart';
import 'providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Bridges Riverpod auth changes to go_router's refresh mechanism.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      if (auth.isLoading) return null; // wait for restore
      final loggedIn = auth.value != null;
      final loggingIn = state.matchedLocation == '/login';
      if (!loggedIn) return loggingIn ? null : '/login';
      if (loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/notes',
        builder: (context, state) => const NotesListScreen(),
      ),
      GoRoute(
        path: '/notes/:index',
        builder: (context, state) => NotesChapterScreen(
          index: int.tryParse(state.pathParameters['index'] ?? '') ?? 0,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/feed',
                builder: (context, state) => const LearningFeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/courses',
                builder: (context, state) => const CoursesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (context, state) =>
            LessonDetailScreen(lessonId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/lesson/:id/quiz',
        builder: (context, state) =>
            QuizScreen(lessonId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/flashcards',
        builder: (context, state) => const FlashcardsScreen(),
      ),
      GoRoute(
        path: '/practice',
        builder: (context, state) {
          final params = state.uri.queryParameters;
          return PracticeScreen(
            scope: practiceScopeFromString(params['scope']),
            scopeId: params['id'],
            count: int.tryParse(params['count'] ?? ''),
          );
        },
      ),
      GoRoute(
        path: '/mock-exam',
        builder: (context, state) => const MockExamScreen(),
      ),
      GoRoute(
        path: '/battle',
        builder: (context, state) => const BattleScreen(),
      ),
      GoRoute(
        path: '/scenario-labs',
        builder: (context, state) => const ScenarioLabsScreen(),
      ),
      GoRoute(
        path: '/skill-tree',
        builder: (context, state) => const SkillTreeScreen(),
      ),
      GoRoute(
        path: '/boss/:sectionId',
        builder: (context, state) =>
            BossFightScreen(sectionId: state.pathParameters['sectionId']!),
      ),
      GoRoute(
        path: '/architecture',
        builder: (context, state) => const ArchitectureBuilderScreen(),
      ),
      GoRoute(
        path: '/career',
        builder: (context, state) => const CareerModeScreen(),
      ),
      GoRoute(
        path: '/review-mistakes',
        builder: (context, state) => const ReviewMistakesScreen(),
      ),
      GoRoute(path: '/saved', builder: (context, state) => const SavedScreen()),
    ],
  );
});
