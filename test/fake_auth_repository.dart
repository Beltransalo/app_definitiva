import 'dart:async';

import 'package:app_definitiva/features/auth/data/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this._signedIn = false, this.displayName});

  bool _signedIn;

  @override
  String? displayName;
  final StreamController<void> _changes =
      StreamController<void>.broadcast(sync: true);

  Object? signInError;
  Object? signUpError;
  Object? resendError;
  Object? signOutError;
  Object? signInWithGoogleError;

  final List<String> calls = [];
  String? lastEmail;
  String? lastPassword;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Stream<void> get changes => _changes.stream;

  void _emitChange() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  @override
  Future<void> signIn(String email, String password) async {
    calls.add('signIn');
    lastEmail = email;
    lastPassword = password;
    if (signInError != null) {
      throw signInError!;
    }
    _signedIn = true;
    _emitChange();
  }

  @override
  Future<void> signUp(String email, String password) async {
    calls.add('signUp');
    lastEmail = email;
    lastPassword = password;
    if (signUpError != null) {
      throw signUpError!;
    }
  }

  @override
  Future<void> resendConfirmation(String email) async {
    calls.add('resendConfirmation');
    lastEmail = email;
    if (resendError != null) {
      throw resendError!;
    }
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    if (signOutError != null) {
      throw signOutError!;
    }
    _signedIn = false;
    _emitChange();
  }

  @override
  Future<bool> signInWithGoogle() async {
    calls.add('signInWithGoogle');
    if (signInWithGoogleError != null) {
      throw signInWithGoogleError!;
    }
    return true;
  }

  Future<void> dispose() => _changes.close();
}
