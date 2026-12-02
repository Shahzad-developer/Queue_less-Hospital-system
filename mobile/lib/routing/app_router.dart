import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/authentication/forgot_password_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/hospitals/hospital_details_screen.dart';
import '../features/hospitals/hospital_list_screen.dart';
import '../features/hospitals/hospital_map_screen.dart';
import '../features/hospitals/hospital_search_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/notifications/notification_preferences_screen.dart';
import '../features/queue/department_select_screen.dart';
import '../features/queue/queue_select_screen.dart';
import '../features/queue/service_select_screen.dart';
import '../features/tickets/ticket_history_screen.dart';
import '../features/tickets/ticket_tracking_screen.dart';
import '../models/department.dart';
import '../models/hospital.dart';
import '../models/service.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/welcome/welcome_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/hospitals',
        builder: (context, state) => const HospitalListScreen(),
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) => const HospitalMapScreen(),
      ),
      GoRoute(
        path: '/hospitals/details',
        builder: (context, state) {
          final hospital = state.extra as Hospital;
          return HospitalDetailsScreen(hospital: hospital);
        },
      ),
      GoRoute(
        path: '/hospitals/search',
        builder: (context, state) => const HospitalSearchScreen(),
      ),
      GoRoute(
        path: '/queue/departments',
        builder: (context, state) {
          final hospital = state.extra as Hospital;
          return DepartmentSelectScreen(hospital: hospital);
        },
      ),
      GoRoute(
        path: '/queue/services',
        builder: (context, state) {
          final map = state.extra as Map<String, dynamic>;
          return ServiceSelectScreen(
            hospital: map['hospital'] as Hospital,
            department: map['department'] as Department,
          );
        },
      ),
      GoRoute(
        path: '/queue/confirm',
        builder: (context, state) {
          final map = state.extra as Map<String, dynamic>;
          return QueueSelectScreen(
            hospital: map['hospital'] as Hospital,
            department: map['department'] as Department,
            service: map['service'] as HospitalService,
          );
        },
      ),
      GoRoute(
        path: '/tickets/tracking',
        builder: (context, state) {
          final ticketId = state.extra as String;
          return TicketTrackingScreen(ticketId: ticketId);
        },
      ),
      GoRoute(
        path: '/tickets/history',
        builder: (context, state) => const TicketHistoryScreen(),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/notification-preferences',
        builder: (context, state) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
