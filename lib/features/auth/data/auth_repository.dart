import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/supabase/supabase_provider.dart';

abstract class AuthRepository {
  bool get isSignedIn;
  String? get displayName;
  Stream<void> get changes;
  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> resendConfirmation(String email);
  Future<bool> signInWithGoogle();
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  bool get isSignedIn => _client.auth.currentSession != null;

  @override
  String? get displayName {
    final value = _client.auth.currentUser?.userMetadata?['full_name'];
    return value is String ? value : null;
  }

  @override
  Stream<void> get changes =>
      _client.auth.onAuthStateChange.map<void>((_) {});

  @override
  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> signUp(String email, String password) async {
    await _client.auth.signUp(email: email, password: password);
  }

  @override
  Future<void> resendConfirmation(String email) async {
    await _client.auth.resend(email: email, type: OtpType.signup);
  }

  @override
  Future<bool> signInWithGoogle() {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? Uri.base.origin : null,
    );
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}

class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository();

  @override
  bool get isSignedIn => false;

  @override
  String? get displayName => null;

  @override
  Stream<void> get changes => Stream<void>.empty();

  @override
  Future<void> signIn(String email, String password) async {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> signUp(String email, String password) async {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> resendConfirmation(String email) async {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<bool> signInWithGoogle() async {
    throw StateError('Supabase is not configured');
  }

  @override
  Future<void> signOut() async {
    throw StateError('Supabase is not configured');
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!Env.isConfigured) {
    return const UnconfiguredAuthRepository();
  }
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});

final googleSignInAvailableProvider = Provider<bool>((ref) => kIsWeb);
