import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// State notifier that manages the authenticated user session.
class AuthNotifier extends Notifier<UserModel?> {
  @override
  UserModel? build() {
    // Keep provider in sync with any underlying auth service changes
    AuthService.instance.addListener(_onAuthChanged);
    ref.onDispose(() {
      AuthService.instance.removeListener(_onAuthChanged);
    });
    return AuthService.instance.currentUser;
  }

  void _onAuthChanged() {
    state = AuthService.instance.currentUser;
  }

  /// Sign In with email or phone and password
  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    final success = await AuthService.instance.signIn(
      identifier: identifier,
      password: password,
    );
    state = AuthService.instance.currentUser;
    return success;
  }

  /// Register a new account
  Future<bool> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    String? address,
  }) async {
    final success = await AuthService.instance.register(
      name: name,
      phone: phone,
      email: email,
      password: password,
      address: address,
    );
    state = AuthService.instance.currentUser;
    return success;
  }

  /// Update user profile details (with optional local image file)
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? email,
    String? address,
    String? notes,
    String? photoUrl,
    String? imageFilePath,
    String? password,
  }) async {
    await AuthService.instance.updateProfile(
      name: name,
      phone: phone,
      email: email,
      address: address,
      notes: notes,
      photoUrl: photoUrl,
      imageFilePath: imageFilePath,
      password: password,
    );
    state = AuthService.instance.currentUser;
  }

  /// Update user password with current password verification
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await AuthService.instance.updatePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    state = AuthService.instance.currentUser;
  }

  /// Log out and reset session
  Future<void> logout() async {
    await AuthService.instance.logout();
    state = null;
  }

  /// Request a password reset OTP
  Future<Map<String, dynamic>> requestPasswordResetOtp(String identifier) {
    return AuthService.instance.requestPasswordResetOtp(identifier);
  }

  /// Verify a password reset OTP
  Future<bool> verifyResetOtp({
    required String identifier,
    required String otp,
  }) {
    return AuthService.instance.verifyResetOtp(
      identifier: identifier,
      otp: otp,
    );
  }

  /// Reset password using OTP
  Future<void> resetPassword({
    required String identifier,
    required String otp,
    required String newPassword,
  }) {
    return AuthService.instance.resetPassword(
      identifier: identifier,
      otp: otp,
      newPassword: newPassword,
    );
  }
}

/// Provider exposing the current authenticated user (or null if guest)
final authProvider = NotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);

/// Boolean provider indicating whether the user is logged in
final isLoggedInProvider = Provider<bool>((ref) {
  final user = ref.watch(authProvider);
  return user != null;
});

/// Provider returning the current user or null
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider);
});
