import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseMessagingProvider {
  final FirebaseMessaging _messaging;

  FirebaseMessagingProvider({FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  Future<void> requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> register() {
    return _messaging.register();
  }

  Stream<String> get onRegistered {
    return _messaging.onRegistered;
  }

  Stream<RemoteMessage> get onMessage {
    return FirebaseMessaging.onMessage;
  }

  Stream<RemoteMessage> get onMessageOpenedApp {
    return FirebaseMessaging.onMessageOpenedApp;
  }

  Future<RemoteMessage?> getInitialMessage() {
    return _messaging.getInitialMessage();
  }

  Future<void> subscribeToTopic(String topic) {
    return _messaging.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) {
    return _messaging.unsubscribeFromTopic(topic);
  }
}