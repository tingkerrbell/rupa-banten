import 'dart:convert';

import 'package:get/get.dart';

import '../../../core/services/local_storage_service.dart';
import '../../models/user_model.dart';
import '../../providers/remote/firebase_auth_provider.dart';
import '../../providers/remote/firestore_provider.dart';
import '../auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuthProvider _authProvider;
  final FirestoreProvider _firestoreProvider;
  final LocalStorageService _localStorage;

  FirebaseAuthRepository({
    FirebaseAuthProvider? authProvider,
    FirestoreProvider? firestoreProvider,
    LocalStorageService? localStorage,
  }) : _authProvider = authProvider ?? FirebaseAuthProvider(),
       _firestoreProvider = firestoreProvider ?? FirestoreProvider(),
       _localStorage = localStorage ?? Get.find<LocalStorageService>();

  static const String _collection = 'users';
  static const String _cachedUserKey = 'cached_auth_user';

  Future<void> _cacheUser(UserModel user) async {
    await _localStorage.saveString(_cachedUserKey, jsonEncode(user.toJson()));
  }

  UserModel? _getCachedUser(String expectedUid) {
    try {
      final json = _localStorage.getString(_cachedUserKey);
      if (json == null) return null;

      final user = UserModel.fromJson(jsonDecode(json) as Map<String, dynamic>);

      return user.uid == expectedUid ? user : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    // Bersihkan sesi dan cache lama agar tidak memakai akun sebelumnya.
    await signOut();

    final credential = await _authProvider.signIn(
      email: email.trim(),
      password: password,
    );

    if (credential.user == null) return null;

    return getCurrentUser();
  }

  @override
  Future<UserModel?> signInWithGoogle({
    String role = 'buyer',
    bool activateRole = false,
  }) async {
    if (!['buyer', 'seller'].contains(role)) {
      throw Exception('Role tidak valid.');
    }

    await signOut();

    final credential = await _authProvider.signInWithGoogle();
    final firebaseUser = credential.user;

    if (firebaseUser == null) return null;

    final document = _firestoreProvider.document(
      '$_collection/${firebaseUser.uid}',
    );

    final snapshot = await document.get();

    late UserModel user;

    if (snapshot.exists && snapshot.data() != null) {
      final existingUser = UserModel.fromJson(snapshot.data()!);

      if (activateRole) {
        final updatedRoles = {...existingUser.roles, role}.toList();

        user = UserModel(
          uid: existingUser.uid,
          name: existingUser.name,
          email: existingUser.email,
          phone: existingUser.phone,
          photoUrl: existingUser.photoUrl,
          roles: updatedRoles,
          activeRole: role,
          createdAt: existingUser.createdAt,
          updatedAt: DateTime.now(),
        );

        await document.set(user.toJson());
      } else {
        user = existingUser;
      }
    } else {
      final now = DateTime.now();

      user = UserModel(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName?.trim().isNotEmpty == true
            ? firebaseUser.displayName!.trim()
            : 'Pengguna Rupa Banten',
        email: firebaseUser.email ?? '',
        photoUrl: firebaseUser.photoURL,
        roles: [role],
        activeRole: role,
        createdAt: now,
        updatedAt: now,
      );

      await document.set(user.toJson());
    }

    if (user.uid != firebaseUser.uid) {
      throw Exception('UID profil tidak sesuai dengan akun Google.');
    }

    await _cacheUser(user);

    return user;
  }

  @override
  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (!['buyer', 'seller'].contains(role)) {
      throw Exception('Role tidak valid.');
    }

    final credential = await _authProvider.signUp(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user;
    if (firebaseUser == null) return null;

    final now = DateTime.now();

    final user = UserModel(
      uid: firebaseUser.uid,
      name: name.trim(),
      email: email.trim(),
      roles: [role],
      activeRole: role,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await _firestoreProvider
          .document('$_collection/${firebaseUser.uid}')
          .set(user.toJson());

      await _cacheUser(user);

      return user;
    } catch (e) {
      // Akun Firebase sudah dibuat, tetapi profil gagal disimpan.
      // Akhiri sesi agar tidak dianggap berhasil login.
      try {
        await _authProvider.signOut();
      } catch (_) {}

      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _authProvider.signOut();
    await _localStorage.remove(_cachedUserKey);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _authProvider.currentUser;

    if (firebaseUser == null) return null;

    try {
      final snapshot = await _firestoreProvider
          .document('$_collection/${firebaseUser.uid}')
          .get();

      if (!snapshot.exists || snapshot.data() == null) {
        await _localStorage.remove(_cachedUserKey);
        return null;
      }

      final user = UserModel.fromJson(snapshot.data()!);

      if (user.uid != firebaseUser.uid) {
        throw Exception('UID profil tidak sesuai dengan akun Firebase.');
      }

      await _cacheUser(user);
      return user;
    } catch (e) {
      final cachedUser = _getCachedUser(firebaseUser.uid);

      if (cachedUser != null) {
        return cachedUser;
      }

      rethrow;
    }
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final updatedUser = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      phone: user.phone,
      photoUrl: user.photoUrl,
      roles: user.roles,
      activeRole: user.activeRole,
      createdAt: user.createdAt,
      updatedAt: DateTime.now(),
    );

    await _firestoreProvider
        .document('$_collection/${user.uid}')
        .update(updatedUser.toJson());

    await _cacheUser(updatedUser);
  }

  @override
  Future<void> resetPassword(String email) {
    return _authProvider.resetPassword(email.trim());
  }

  @override
  Future<void> updateActiveRole({
    required String uid,
    required String role,
  }) async {
    final snapshot = await _firestoreProvider
        .document('$_collection/$uid')
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      throw Exception('Data pengguna tidak ditemukan.');
    }

    final user = UserModel.fromJson(snapshot.data()!);

    if (!user.roles.contains(role)) {
      throw Exception('Pengguna tidak memiliki akses ke role $role.');
    }

    final updatedUser = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      phone: user.phone,
      photoUrl: user.photoUrl,
      roles: user.roles,
      activeRole: role,
      createdAt: user.createdAt,
      updatedAt: DateTime.now(),
    );

    await _firestoreProvider.document('$_collection/$uid').update({
      'activeRole': role,
      'updatedAt': updatedUser.updatedAt!.toIso8601String(),
    });

    await _cacheUser(updatedUser);
  }
}
