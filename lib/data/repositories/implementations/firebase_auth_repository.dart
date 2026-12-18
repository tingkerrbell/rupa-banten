import '../../models/user_model.dart';
import '../../providers/remote/firebase_auth_provider.dart';
import '../../providers/remote/firestore_provider.dart';
import '../auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuthProvider _authProvider;
  final FirestoreProvider _firestoreProvider;

  FirebaseAuthRepository({
    FirebaseAuthProvider? authProvider,
    FirestoreProvider? firestoreProvider,
  }) : _authProvider = authProvider ?? FirebaseAuthProvider(),
       _firestoreProvider = firestoreProvider ?? FirestoreProvider();

  static const String _collection = 'users';

  @override
  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _authProvider.signIn(
      email: email,
      password: password,
    );

    final firebaseUser = credential.user;
    if (firebaseUser == null) return null;

    return getCurrentUser();
  }

  @override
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
      email: email,
      password: password,
    );

    final firebaseUser = credential.user;
    if (firebaseUser == null) return null;

    final now = DateTime.now();

    final user = UserModel(
      uid: firebaseUser.uid,
      name: name,
      email: email,
      roles: [role],
      activeRole: role,
      createdAt: now,
      updatedAt: now,
    );

    await _firestoreProvider
        .document('$_collection/${firebaseUser.uid}')
        .set(user.toJson());

    return user;
  }

  @override
  Future<void> signOut() {
    return _authProvider.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _authProvider.currentUser;
    if (firebaseUser == null) return null;

    final snapshot = await _firestoreProvider
        .document('$_collection/${firebaseUser.uid}')
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return UserModel.fromJson(snapshot.data()!);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _firestoreProvider.document('$_collection/${user.uid}').update({
      ...user.toJson(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> resetPassword(String email) {
    return _authProvider.resetPassword(email);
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

    await _firestoreProvider.document('$_collection/$uid').update({
      'activeRole': role,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
