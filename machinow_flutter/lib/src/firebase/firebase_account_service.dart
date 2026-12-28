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
  String _adminStatus = 'guest';
  String? _checkedUid;

  /// Done once someone is signed in (an anonymous guest at least), or after
  /// a few seconds without an answer. The app draws its first screen without
  /// waiting for this; the stores wait, because the rules only show photos and
  /// posts to signed-in phones.
  late final Future<void> ready = _signInGuest();

  Future<void> _signInGuest() async {
    if (_auth.currentUser != null) return;
    try {
      await _auth.signInAnonymously().timeout(const Duration(seconds: 20));
    } on FirebaseAuthException catch (e) {
      // Offline at start-up: the app still opens and Firestore retries later.
      debugPrint('Anonymous sign-in failed: ${e.code}');
    } on TimeoutException {
      debugPrint('Anonymous sign-in is slow');
    }
  }

  /// The server's clock, read from a new sign-in token: Firebase writes the
  /// time of issue into it. Null before someone is signed in; see [ready].
  Future<DateTime?> serverTime() async {
    final token = await _user?.getIdTokenResult(true);
    return token?.issuedAtTime;
  }

  Future<void> _refresh() async {
    final user = _user;
    final uid = user?.uid;
    if (uid != _checkedUid) {
      _checkedUid = uid;
      _isAdmin = false;
      _adminStatus = switch (user) {
        null => 'signed out',
        _ when user.isAnonymous => 'guest',
        _ when !user.emailVerified => 'email not verified, so not on the team',
        _ => 'checking team…',
      };
      _changes.add(null);
      if (user != null && !user.isAnonymous && user.emailVerified) {
        await _probeAdmin(uid!);
      }
    }
    _changes.add(null);
  }

  /// Asks the server whether [uid] may read the admin-only inbox.
  ///
  /// permission-denied means "not on the team list" and is final. Anything
  /// else (still connecting, offline, a slow start on a phone) is retried a few
  /// times, so a bad moment at start-up doesn't hide the admin tools until the
  /// next sign-in.
  Future<void> _probeAdmin(String uid) async {
    for (var attempt = 0; attempt < _probeDelays.length + 1; attempt++) {
      if (_checkedUid != uid) return;
      try {
        await _db.collection('support').limit(1).get(const GetOptions(source: Source.server));
        if (_checkedUid == uid) {
          _isAdmin = true;
          _adminStatus = 'team ✓';
        }
        return;
      } on FirebaseException catch (e) {
        if (e.code == 'permission-denied') {
          if (_checkedUid == uid) _adminStatus = 'not on the team list in the rules';
          return;
        }
        if (_checkedUid == uid) _adminStatus = 'team check failed (${e.code}), retrying';
        debugPrint('Admin check failed (${e.code}), retrying');
      }
      if (attempt < _probeDelays.length) await Future<void>.delayed(_probeDelays[attempt]);
    }
  }

  static const _probeDelays = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
  ];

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
    if (ids.contains('google.com')) return 'Google';
    if (ids.contains('apple.com')) return 'Apple';
    return 'email';
  }

  @override
  bool get isAdmin => _isAdmin && _user?.uid == _checkedUid;

  @override
  String get adminStatus => _adminStatus;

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
  bool get offersApple =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  Future<void> signInWithApple() => _guard(() async {
    await _auth.signInWithProvider(_apple());
  });

  static AppleAuthProvider _apple() => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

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

  @override
  Future<void> deleteAccount({String? password}) => _guard(() async {
    final user = _user;
    if (user == null || user.isAnonymous) return;
    final uid = user.uid;

    // Firebase only deletes a sign-in that was used a moment ago, so check
    // who this is first. It also stops someone else on an unlocked phone.
    String? appleCode;
    if (password != null && user.email != null) {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
    } else if (provider == 'Apple') {
      final again = await user.reauthenticateWithProvider(_apple());
      appleCode = again.additionalUserInfo?.authorizationCode;
    } else {
      final google = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
      if (kIsWeb) {
        await user.reauthenticateWithPopup(google);
      } else {
        await user.reauthenticateWithProvider(google);
      }
    }

    // Apart, so an older copy of the rules (without warnings) can't block
    // the rest of the deletion.
    try {
      await _db.collection('warnings').doc(uid).delete();
    } on FirebaseException catch (e) {
      debugPrint('Warning not deleted: ${e.code}');
    }

    // Everything stored under this account, then the account itself.
    final docs = <DocumentReference<Map<String, dynamic>>>[
      ...(await _db.collection('posts').where('restaurantId', isEqualTo: uid).get()).docs.map(
        (d) => d.reference,
      ),
      ...(await _db.collection('photos').where('owner', isEqualTo: uid).get()).docs.map(
        (d) => d.reference,
      ),
      ...(await _db.collection('insights').doc(uid).collection('days').get()).docs.map(
        (d) => d.reference,
      ),
      _db.collection('shopChecks').doc(uid),
      _db.collection('restaurants').doc(uid),
      // After the shop: the rules keep it for as long as the shop exists.
      _db.collection('shopContacts').doc(uid),
    ];
    for (var start = 0; start < docs.length; start += 400) {
      final batch = _db.batch();
      for (final doc in docs.skip(start).take(400)) {
        batch.delete(doc);
      }
      await batch.commit();
    }
    // Apple asks apps to cut the link to the Apple ID too.
    if (appleCode != null) {
      try {
        await _auth.revokeTokenWithAuthorizationCode(appleCode);
      } on FirebaseAuthException catch (e) {
        debugPrint('Apple token revoke failed: ${e.code}');
      }
    }
    await user.delete();
    try {
      await _auth.signInAnonymously();
    } on FirebaseAuthException catch (e) {
      debugPrint('Anonymous sign-in failed: ${e.code}');
    }
  });

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw SignInException(switch (e.code) {
        'user-mismatch' => SignInProblem.differentAccount,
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
    } on FirebaseException catch (e) {
      debugPrint('Account step failed: ${e.code}');
      throw SignInException(e.code == 'unavailable' ? SignInProblem.network : SignInProblem.other);
    }
  }
}
