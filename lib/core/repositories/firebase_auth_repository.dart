import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../models/app_user.dart';
import 'auth_repository.dart';

/// Firebase Auth + Google Sign-In implementation (PRD Phase 1).
///
/// Web uses the Firebase popup flow directly. Mobile uses google_sign_in v7 to
/// obtain an ID token, then exchanges it for a Firebase credential.
///
/// NOTE (Android): for `idToken` to be populated, google_sign_in v7 needs the
/// Web client ID as `serverClientId` in [GoogleSignIn.initialize]. It is read
/// from google-services.json automatically on most setups; if idToken is null,
/// pass it explicitly here.
class FirebaseAuthRepository implements AuthRepository {
  /// Web client ID (oauth_client type 3 from google-services.json). Required on
  /// Android for google_sign_in v7 to return a Firebase-usable `idToken`.
  static const _serverClientId =
      '102021779775-hi4jj1sua7ctrof6t90djtbb4r3judpo.apps.googleusercontent.com';

  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  bool _gsiReady = false;

  AppUser _map(fb.User u) => AppUser(
        uid: u.uid,
        displayName: u.displayName ?? u.email ?? 'Learner',
        email: u.email,
      );

  @override
  Future<AppUser?> currentUser() async {
    // Wait for Firebase to restore the persisted session (or confirm none).
    final user = await _auth.authStateChanges().first;
    return user == null ? null : _map(user);
  }

  @override
  Future<AppUser> signIn({String displayName = 'Learner'}) async {
    if (kIsWeb) {
      final cred = await _auth.signInWithPopup(fb.GoogleAuthProvider());
      return _map(cred.user!);
    }

    if (!_gsiReady) {
      await GoogleSignIn.instance
          .initialize(serverClientId: _serverClientId);
      _gsiReady = true;
    }
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
    final userCred = await _auth.signInWithCredential(credential);
    return _map(userCred.user!);
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // best effort; Firebase sign-out below is the source of truth
      }
    }
    await _auth.signOut();
  }
}
