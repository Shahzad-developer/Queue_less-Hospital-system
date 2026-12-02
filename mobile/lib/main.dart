import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'routing/app_router.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase and Notification Service with graceful fallback
  try {
    await Firebase.initializeApp();
    await NotificationService().initialize(
      onNotificationTap: (route, data) {
        if (data['ticket_id'] != null && route == '/tickets/tracking') {
          AppRouter.router.push('/tickets/tracking', extra: data['ticket_id']);
        } else {
          AppRouter.router.push(route);
        }
      },
    );
  } catch (_) {
    // Graceful offline/test fallback when google-services.json is pending deployment
  }

  runApp(
    const ProviderScope(
      child: QueueLessApp(),
    ),
  );
}

class QueueLessApp extends StatelessWidget {
  const QueueLessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'QueueLess',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
