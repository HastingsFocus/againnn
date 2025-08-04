import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'routes/app_routes.dart';
import 'pages/sign_in_page.dart';
import 'pages/sign_up_page.dart';
import 'pages/home_page.dart';
import 'pages/profile_setup.dart';    // added
import 'pages/profile_edit_page.dart';
import 'pages/chat_page.dart';             // added

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('🔔 BG message: ${message.notification?.title}: ${message.notification?.body}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clean Auth App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      initialRoute: AppRoutes.signIn,
      routes: {
        AppRoutes.signIn: (_) => SignInPage(),
        AppRoutes.signUp: (_) => SignUpPage(),
        AppRoutes.home: (_) => HomePage(),
        AppRoutes.profileSetup: (_) => ProfileSetupPage(),   // added
        AppRoutes.editProfile: (_) => ProfileEditPage(),
        AppRoutes.chat: (_) => ChatPage(),                   // added
      },
    );
  }
}
