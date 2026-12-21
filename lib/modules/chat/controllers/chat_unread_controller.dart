import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../presentation/controller/auth_controller.dart';

class ChatUnreadController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthController _auth = Get.find<AuthController>();

  final RxInt unreadCount = 0.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  Worker? _authWorker;

  String? _listeningUid;

  @override
  void onInit() {
    super.onInit();

    _authWorker = ever(_auth.currentUser, (_) => _bindToCurrentUser());

    _bindToCurrentUser();
  }

  void _bindToCurrentUser() {
    final uid = _auth.currentUser.value?.uid;

    if (uid == _listeningUid) return;

    _listeningUid = uid;

    unawaited(_subscription?.cancel() ?? Future<void>.value());
    _subscription = null;
    unreadCount.value = 0;

    if (uid == null) return;

    _subscription = _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .listen(
          (snapshot) {
            var total = 0;

            for (final document in snapshot.docs) {
              final data = document.data();
              final counts = data['unreadCounts'] as Map<String, dynamic>?;

              final count = counts?[uid];

              if (count is num) {
                total += count.toInt();
              }
            }

            unreadCount.value = total;
          },
          onError: (error) {
            debugPrint('CHAT UNREAD ERROR: $error');
          },
        );
  }

  @override
  void onClose() {
    _authWorker?.dispose();

    unawaited(_subscription?.cancel() ?? Future<void>.value());

    super.onClose();
  }
}
