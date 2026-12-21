import '../models/user_model.dart';

abstract class AuthRepository {
  Future<UserModel?> signIn({required String email, required String password});
  Future<UserModel?> signInWithGoogle({
    String role = 'buyer',
    bool activateRole = false,
  });
  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  });

  Future<void> signOut();

  Future<UserModel?> getCurrentUser();

  Future<void> updateUser(UserModel user);

  Future<void> resetPassword(String email);

  Future<void> updateActiveRole({required String uid, required String role});
}
