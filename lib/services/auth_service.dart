import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class AuthService {
  final SupabaseClient _client = SupabaseConfig.client;

  // Sign Up with Email and Password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'first_name': firstName,
          'last_name': lastName,
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Sign In with Email and Password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      // Check if email is verified
      if (response.user != null && response.user!.emailConfirmedAt == null) {
        throw Exception('Email not confirmed. Please verify your email address.');
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  // Reset Password
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  // Update Password
  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Get Current User
  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  // Check if User is Logged In
  bool isLoggedIn() {
    return _client.auth.currentUser != null;
  }

  // Continue as Guest
  Future<void> continueAsGuest() async {
    // Create anonymous session or use local storage
    // For now, we'll just navigate without authentication
    // You can implement anonymous auth if needed
  }

  // Listen to Auth State Changes
  Stream<AuthState> get authStateChanges {
    return _client.auth.onAuthStateChange;
  }

  // Enable Multi-Factor Authentication (MFA/2FA)
  Future<AuthMFAEnrollResponse> enrollMFA() async {
    try {
      final response = await _client.auth.mfa.enroll(
        issuer: 'SolarBuddy',
        factorType: FactorType.totp,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Challenge MFA (verify enrollment or sign in)
  Future<AuthMFAChallengeResponse> createMFAChallenge(String factorId) async {
    try {
      final response = await _client.auth.mfa.challenge(
        factorId: factorId,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Verify MFA code
  Future<AuthMFAVerifyResponse> verifyMFACode({
    required String factorId,
    required String challengeId,
    required String code,
  }) async {
    try {
      final response = await _client.auth.mfa.verify(
        factorId: factorId,
        challengeId: challengeId,
        code: code,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Unenroll MFA (disable 2FA)
  Future<AuthMFAUnenrollResponse> unenrollMFA(String factorId) async {
    try {
      final response = await _client.auth.mfa.unenroll(factorId);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Get MFA factors
  Future<AuthMFAListFactorsResponse> getMFAFactors() async {
    try {
      final response = await _client.auth.mfa.listFactors();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Get Assurance Level (AAL)
  Future<AuthMFAGetAuthenticatorAssuranceLevelResponse> getAssuranceLevel() async {
    try {
      final response = await _client.auth.mfa.getAuthenticatorAssuranceLevel();
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
