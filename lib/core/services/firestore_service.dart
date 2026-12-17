import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class FirestoreService extends GetxService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> collection(
    String path,
  ) {
    return _firestore.collection(path);
  }

  DocumentReference<Map<String, dynamic>> document(
    String path,
  ) {
    return _firestore.doc(path);
  }

  Future<void> setData({
    required String path,
    required Map<String, dynamic> data,
    bool merge = true,
  }) {
    return _firestore.doc(path).set(
      data,
      SetOptions(merge: merge),
    );
  }

  Future<Map<String, dynamic>?> getData(String path) async {
    final snapshot = await _firestore.doc(path).get();
    return snapshot.data();
  }

  Future<void> deleteData(String path) {
    return _firestore.doc(path).delete();
  }
}