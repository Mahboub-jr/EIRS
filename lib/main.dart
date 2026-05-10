import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'firebase_options.dart';
import 'services/push_notification_service.dart';
import 'core/navigation/navigator_key.dart';

import 'core/theme/theme_provider.dart';
import 'features/auth/state/auth_provider.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/navigation/bottom_nav_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Setup Background Message Handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // 3. Initialize Push Notification Service
  await PushNotificationService.initialize();

  runApp(
    const ProviderScope(
      child: GargaarApp(),
    ),
  );
}

class GargaarApp extends ConsumerWidget {
  const GargaarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final authState = ref.watch(authProvider);

    Widget home;

    if (authState.isLoading) {
      home = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (authState.isAuthenticated) {
      home = const BottomNavShell();
    } else {
      home = LoginScreen(); // ❗ removed const (important)
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      themeMode: themeMode,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: home,
    );
  }
}