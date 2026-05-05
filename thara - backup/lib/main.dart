import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:thara/screens/splash_screen.dart';
import 'package:thara/services/local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Initialize Local Notifications
  await LocalNotificationService.initialize();
  
  // Handle foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('Got a message whilst in the foreground!');
    debugPrint('Message data: ${message.data}');

    if (message.notification != null) {
      debugPrint('Message also contained a notification: ${message.notification}');
      LocalNotificationService.showNotification(message);
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TharaGenix',
      theme: ThemeData(
        fontFamily: 'Inter',
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Color(0xFF00BCD4),
          selectionColor: Color(0x3300BCD4),
          selectionHandleColor: Color(0xFF00BCD4),
        ),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00BCD4),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
