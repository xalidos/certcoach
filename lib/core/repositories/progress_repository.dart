import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/progress.dart';

/// Progress Engine storage abstraction (PRD §34). Local impl keeps the app
/// fully functional offline; the Firestore impl (commented stub below) maps
/// onto users/{uid}/... sub-collections without touching callers.
abstract class ProgressRepository {
  Future<UserProgress> load(String uid);
  Future<void> save(String uid, UserProgress progress);
}

class LocalProgressRepository implements ProgressRepository {
  String _key(String uid) => 'progress_$uid';

  @override
  Future<UserProgress> load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(uid));
    if (raw == null) return const UserProgress();
    return UserProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(String uid, UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(uid), jsonEncode(progress.toJson()));
  }
}

// ---------------------------------------------------------------------------
// FUTURE: FirestoreProgressRepository (PRD Phase 1 acceptance criteria)
//
// class FirestoreProgressRepository implements ProgressRepository {
//   // users/{uid}/lessonProgress/{lessonId}
//   // users/{uid}/quizResults/{resultId}
//   // users/{uid} -> profile, streak, xp, lastStudyDate
//   // Guarantees progress survives app reinstall once Firebase is configured.
// }
// ---------------------------------------------------------------------------
