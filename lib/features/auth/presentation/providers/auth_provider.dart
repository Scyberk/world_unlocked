// lib/features/auth/presentation/providers/auth_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.userId,
  });

  final AuthStatus status;
  final String? userId;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isUnknown => status == AuthStatus.unknown;
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Phase 8 will initialize Google Sign-In here and
    // listen to an auth stream. For now, start unknown
    // and resolve to unauthenticated after a short delay
    // so the splash screen can demonstrate redirect behaviour.
    _initAuth();
    return const AuthState(status: AuthStatus.unknown);
  }

  Future<void> _initAuth() async {
    // Stub: simulate async auth check (e.g. restoring a session)
    await Future<void>.delayed(const Duration(seconds: 2));
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> signIn() async {
    // Stub: Phase 8 replaces this with GoogleSignIn flow
    state = const AuthState(
      status: AuthStatus.authenticated,
      userId: 'stub-user-id',
    );
  }

  Future<void> signOut() async {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);