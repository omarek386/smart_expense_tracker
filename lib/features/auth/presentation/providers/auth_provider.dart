import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

// State Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthInitial()) {
    checkCurrentUser();
  }

  Future<void> checkCurrentUser() async {
    state = const AuthLoading();
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        state = AuthAuthenticated(user);
      } else {
        state = const AuthUnauthenticated();
      }
    } catch (e) {
      state = AuthError("Failed to verify user session: ${e.toString()}");
    }
  }

  Future<bool> login(String email, String password) async {
    state = const AuthLoading();
    try {
      final user = await _repository.login(email, password);
      if (user != null) {
        state = AuthAuthenticated(user);
        return true;
      } else {
        state = const AuthError("Invalid email or password");
        return false;
      }
    } catch (e) {
      state = AuthError("An error occurred during login: ${e.toString()}");
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    state = const AuthLoading();
    try {
      final success = await _repository.register(email, password, name);
      if (success) {
        final user = await _repository.getCurrentUser();
        if (user != null) {
          state = AuthAuthenticated(user);
          return true;
        }
      }
      state = const AuthError("Email is already registered");
      return false;
    } catch (e) {
      state = AuthError(
        "An error occurred during registration: ${e.toString()}",
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = const AuthLoading();
    try {
      await _repository.logout();
      state = const AuthUnauthenticated();
    } catch (e) {
      state = AuthError("Failed to log out: ${e.toString()}");
    }
  }
}

// Provider definition
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
