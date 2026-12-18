import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/firebase/firestore_restaurant_repository.dart';
import 'package:machinow/src/services/account_service.dart';
import 'package:machinow/src/state/app_state.dart';

import 'helpers.dart';

/// Stands in for Firebase Auth.
class FakeAccount implements AccountService {
  FakeAccount({this.uid = 'guest-uid'});

  @override
  String? uid;
  @override
  String? email;
  @override
  String? provider;
  @override
  bool isAdmin = false;
  @override
  String get adminStatus => isAdmin ? 'team ✓' : 'not on the team list in the rules';
  SignInProblem? failWith;

  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  void _signIn(String how, String mail) {
    uid = 'owner-uid';
    provider = how;
    email = mail;
    _changes.add(null);
  }

  @override
  bool offersApple = false;

  @override
  Future<void> signInWithApple() async {
    if (failWith case final problem?) throw SignInException(problem);
    _signIn('Apple', 'hidden@privaterelay.appleid.com');
  }

  @override
  Future<void> signInWithGoogle() async {
    if (failWith case final problem?) throw SignInException(problem);
    _signIn('Google', 'owner@example.com');
  }

  @override
  Future<void> signInWithEmail(String email, String password, {required bool createAccount}) async {
    if (failWith case final problem?) throw SignInException(problem);
    _signIn('email', email);
  }

  String? passwordUsed;
  bool deleted = false;

  @override
  Future<void> deleteAccount({String? password}) async {
    if (failWith case final problem?) throw SignInException(problem);
    passwordUsed = password;
    deleted = true;
    await signOut();
  }

  @override
  Future<void> signOut() async {
    uid = 'guest-uid';
    provider = null;
    email = null;
    isAdmin = false;
    _changes.add(null);
  }
}

void main() {
  test('whole numbers from the web come back as ints, fractions stay', () {
    final fixed = wholeNumbersAsInt({
      'updatedAt': 1765000000000.0,
      'lat': 35.6595,
      'busyHours': [12.0, 19.0],
      'name': 'Everest',
    });
    expect(fixed['updatedAt'], isA<int>());
    expect(fixed['lat'], 35.6595);
    expect(fixed['busyHours'], [12, 19]);
    expect(fixed['name'], 'Everest');
  });

  test('a guest is live but not signed in, and has no shop', () async {
    final state = await makeState(account: FakeAccount(), isAdmin: true);
    expect(state.isLive, isTrue);
    expect(state.isSignedIn, isFalse);
    // The preview admin flag never applies in the live app.
    expect(state.isAdmin, isFalse);
    expect(state.myRestaurant, isNull);
  });

  test('signing in as an owner uses the account id for the shop', () async {
    final account = FakeAccount();
    final state = await makeState(account: account);
    await state.signInWithGoogle(UserRole.owner);
    expect(state.isSignedIn, isTrue);
    expect(state.accountProvider, 'Google');
    expect(state.accountEmail, 'owner@example.com');
    expect(state.role, UserRole.owner);
    expect(state.newShopId(), 'owner-uid');
  });

  test('a failed sign-in keeps the person a guest', () async {
    final account = FakeAccount()..failWith = SignInProblem.wrongPassword;
    final state = await makeState(account: account);
    await expectLater(
      state.signInWithEmail('a@b.jp', 'secret123', UserRole.owner, createAccount: false),
      throwsA(isA<SignInException>()),
    );
    expect(state.isSignedIn, isFalse);
    expect(state.role, isNull);
  });

  test('logging out goes back to a guest', () async {
    final account = FakeAccount();
    final state = await makeState(account: account);
    await state.signInWithEmail('a@b.jp', 'secret123', UserRole.owner, createAccount: true);
    await state.logOut();
    expect(state.isSignedIn, isFalse);
    expect(account.uid, 'guest-uid');
  });

  test('admin tools follow the server answer', () async {
    final account = FakeAccount()..isAdmin = true;
    final state = await makeState(account: account, isAdmin: false);
    expect(state.isAdmin, isTrue);
  });

  test('the team check is shown for signed-in accounts only', () async {
    final account = FakeAccount();
    final state = await makeState(account: account);
    expect(state.adminStatus, isNull);
    await state.signInWithGoogle(UserRole.owner);
    expect(state.adminStatus, 'not on the team list in the rules');
    account.isAdmin = true;
    expect(state.adminStatus, 'team ✓');
  });

  test('deleting an account removes the sign-in and goes back to a guest', () async {
    final account = FakeAccount();
    final state = await makeState(account: account);
    await state.signInWithEmail('o@example.com', 'secret12', UserRole.owner, createAccount: false);
    await state.deleteAccount(password: 'secret12');
    expect(account.deleted, isTrue);
    expect(account.passwordUsed, 'secret12');
    expect(state.isSignedIn, isFalse);
    expect(state.role, isNull);
  });

  test('a failed identity check keeps the account', () async {
    final account = FakeAccount();
    final state = await makeState(account: account);
    await state.signInWithGoogle(UserRole.owner);
    account.failWith = SignInProblem.differentAccount;
    await expectLater(state.deleteAccount(), throwsA(isA<SignInException>()));
    expect(account.deleted, isFalse);
    expect(state.isSignedIn, isTrue);
  });

  test('Apple sign-in is offered only where the account service offers it', () async {
    final account = FakeAccount();
    final state = await makeState(account: account);
    expect(state.offersApple, isFalse);
    account.offersApple = true;
    expect(state.offersApple, isTrue);
    await state.signInWithApple(UserRole.owner);
    expect(state.accountProvider, 'Apple');
    expect(state.role, UserRole.owner);
  });
}
