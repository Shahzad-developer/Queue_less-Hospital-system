import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../services/notification_service.dart';
import '../services/supabase_service.dart';

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

class AuthStateNotifier extends StateNotifier<AsyncValue<UserProfile?>> {
  final SupabaseService _supabaseService;

  AuthStateNotifier(this._supabaseService) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    if (_supabaseService.isAuthenticated) {
      final profile = await _supabaseService.fetchCurrentUserProfile();
      state = AsyncValue.data(profile);
      await NotificationService().registerDevice();
      NotificationService().startRealtimeSubscription();
    } else {
      state = const AsyncValue.data(null);
    }

    _supabaseService.authStateChanges.listen((data) async {
      if (data.session != null) {
        final profile = await _supabaseService.fetchCurrentUserProfile();
        state = AsyncValue.data(profile);
        await NotificationService().registerDevice();
        NotificationService().startRealtimeSubscription();
      } else {
        state = const AsyncValue.data(null);
      }
    });
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await _supabaseService.signInWithPassword(email: email, password: password);
      final profile = await _supabaseService.fetchCurrentUserProfile();
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _supabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      );
      final profile = await _supabaseService.fetchCurrentUserProfile();
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> signOut() async {
    await NotificationService().unregisterDevice();
    await _supabaseService.signOut();
    state = const AsyncValue.data(null);
  }
}

final authProvider = StateNotifierProvider<AuthStateNotifier, AsyncValue<UserProfile?>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return AuthStateNotifier(service);
});
