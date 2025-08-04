import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  static Future<void> initNotifications(BuildContext context) async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Notification permission granted');

      final token = await _messaging.getToken();
      print('📱 FCM Token: $token');
      if (token != null) {
        await FirebaseFirestore.instance.collection('users').doc(currentUserId).update({
          'fcmToken': token,
        });
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📩 Foreground message: ${message.notification?.title} - ${message.notification?.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${message.notification?.title}: ${message.notification?.body}')),
        );
      });
    } else {
      print('❌ Notification permission denied');
    }
  }
}
