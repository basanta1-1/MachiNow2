import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/account_service.dart';

/// [AccountService] on Firebase Auth.
///
/// Guests get an anonymous account so Firestore rules can tell phones apart
/// without asking anyone to sign in.
///
/// Who is admin is decided only by `firestore.rules`. The app asks the server
/// (it tries to read the admin-only support inbox) instead of keeping its own
/// copy of the list, so the two can never disagree.
class FirebaseAccountService implements AccountService {
  FirebaseAccountService(this._auth, this._db) {
    _authChanges = _auth.userChanges().listen((_) => _refresh());
    _refresh();
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final _changes = StreamController<void>.broadcast();
  late final StreamSubscription<User?> _authChanges;
  bool _isAdmin = false;
  String? _checkedUid;

  /// Makes sure someone is signed in (an anonymous guest at least).
  static Future<FirebaseAccountService> start(FirebaseAuth auth, FirebaseFirestore db) async {
    if (auth.currentUser == null) {
      try {
        await auth.signInAnonymously();
      } on FirebaseAuthException catch (e) {
        // Offline at start-up: the app still opens and Firestore retries later.
        debugPrint('Anonymous sign-in failed: ${e.code}');
      }
    }
    return FirebaseAccountService(auth, db);
  }

  Future<void> _refresh() async {
    final user = _user;
    final uid = user?.uid;
    if (uid != _checkedUid) {
      _checkedUid = uid;
      _isAdmin = false;
      _changes.add(null);
      if (user != null && !user.isAnonymous && user.emailVerified) {
        try {
          await _db.collection('support').limit(1).get();
          if (_checkedUid == uid) _isAdmin = true;
        } on FirebaseException {
          // permission-denied: not on the team list. Offline: try next time.
        }
      }
    }
    _changes.add(null);
  }

  void dispose() {
    _authChanges.cancel();
    _changes.close();
  }

  User? get _user => _auth.currentUser;

  @override
  String? get uid => _user?.uid;

  @override
  String? get email => _user?.email;

  @override
  String? get provider {
    final user = _user;
    if (user == null || user.isAnonymous) return null;
    final ids = user.providerData.map((p) => p.providerId);
    return ids.contains('google.com') ? 'Google' : 'email';
  }

  @override
  bool get isAdmin => _isAdmin && _user?.uid == _checkedUid;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    final google = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
    if (kIsWeb) {
      await _auth.signInWithPopup(google);
    } else {
      await _auth.signInWithProvider(google);
    }
  });

  @override
  Future<void> signInWithEmail(String email, String password, {required bool createAccount}) =>
      _guard(() async {
        final address = email.trim();
        if (createAccount) {
          await _auth.createUserWithEmailAndPassword(email: address, password: password);
        } else {
          await _auth.signInWithEmailAndPassword(email: address, password: password);
        }
      });

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _auth.signInAnonymously();
    } on FirebaseAuthException catch (e) {
      debugPrint('Anonymous sign-in failed: ${e.code}');
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw SignInException(switch (e.code) {
        'popup-closed-by-user' ||
        'cancelled-popup-request' ||
        'web-context-canceled' => SignInProblem.cancelled,
        'wrong-password' ||
        'user-not-found' ||
        'invalid-credential' ||
        'invalid-login-credentials' => SignInProblem.wrongPassword,
        'email-already-in-use' || 'credential-already-in-use' => SignInProblem.emailInUse,
        'weak-password' => SignInProblem.weakPassword,
        'invalid-email' => SignInProblem.badEmail,
        'network-request-failed' => SignInProblem.network,
        _ => SignInProblem.other,
      });
    }
  }
}
