import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../../notifications/push_registration.dart';
import '../data/app_user.dart';
import '../data/auth_repository.dart';

enum AuthStatus {
  /// App just started: checking for saved tokens (splash is shown).
  loading,

  /// No tokens: the user can log in or browse as a guest.
  loggedOut,

  loggedIn,
}

class AuthState {
  const AuthState._(this.status, [this.user]);

  const AuthState.loading() : this._(AuthStatus.loading);
  const AuthState.loggedOut() : this._(AuthStatus.loggedOut);
  const AuthState.loggedIn(AppUser? user) : this._(AuthStatus.loggedIn, user);

  final AuthStatus status;

  /// Null when logged out, or when the app started offline and couldn't
  /// load the profile yet.
  final AppUser? user;

  bool get isLoggedIn => status == AuthStatus.loggedIn;

  /// A new user who hasn't saved a name yet must see the profile screen.
  bool get needsProfile {
    final u = user;
    return isLoggedIn && u != null && !u.profileCompleted;
  }
}

/// The app-wide login state. Screens change it through these methods,
/// and the router watches it to decide which screen to show.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Tokens deleted anywhere (logout, or the refresh token was rejected)
    // means the user is logged out.
    final sub = ref
        .read(tokenStorageProvider)
        .cleared
        .listen((_) => state = const AuthState.loggedOut());
    ref.onDispose(sub.cancel);

    _restoreSession();
    return const AuthState.loading();
  }

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  /// On app start: saved tokens → logged in, otherwise logged out.
  Future<void> _restoreSession() async {
    // Keep the splash visible for a moment, even when the check is instant.
    final minSplash = Future<void>.delayed(const Duration(milliseconds: 800));
    AuthState next;
    if (!await _repo.hasSession()) {
      next = const AuthState.loggedOut();
    } else {
      try {
        next = AuthState.loggedIn(await _repo.getMe());
      } on ApiException catch (e) {
        // 401: the saved session is no longer valid.
        // Anything else (e.g. offline): stay logged in, load the profile later.
        next = e.isUnauthorized
            ? const AuthState.loggedOut()
            : const AuthState.loggedIn(null);
      }
    }
    await minSplash;
    state = next;
  }

  /// Throws [ApiException] (wrong code, expired, locked, ...).
  Future<void> verifyOtp(String phone, String otp) async {
    final result = await _repo.verifyOtp(phone, otp);
    state = AuthState.loggedIn(result.user);
  }

  /// Throws [ApiException] (e.g. email already in use).
  Future<void> saveProfile({required String name, String? email}) async {
    final user = await _repo.updateProfile(name: name, email: email);
    state = AuthState.loggedIn(user);
  }

  /// Throws [ApiException] when the profile can't be loaded.
  Future<void> refreshUser() async {
    state = AuthState.loggedIn(await _repo.getMe());
  }

  /// For good. Throws [ApiException], e.g. while an order is still open.
  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    // Django already forgot this phone: only the offers have to stop.
    ref.read(pushRegistrationProvider).forget();
    state = const AuthState.loggedOut();
  }

  Future<void> logout() async {
    // First, because Django only does this for somebody who is logged in.
    await ref.read(pushRegistrationProvider).remove();
    await _repo.logout();
    state = const AuthState.loggedOut();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
