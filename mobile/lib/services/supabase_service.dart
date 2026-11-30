import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/app_config.dart';
import '../core/errors/app_exceptions.dart';
import '../models/department.dart';
import '../models/hospital.dart';
import '../models/queue.dart';
import '../models/queue_ticket.dart';
import '../models/service.dart';
import '../models/user_profile.dart';

class SupabaseService {
  final SupabaseClient _client;

  SupabaseService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  SupabaseClient get client => _client;

  // ================= AUTHENTICATION =================

  User? get currentUser => _client.auth.currentUser;
  bool get isAuthenticated => currentUser != null;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          if (phone != null) 'phone': phone,
        },
      );
      return response;
    } on AuthException catch (e) {
      throw AppException(e.message, code: e.statusCode);
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw AppException(e.message, code: e.statusCode);
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw AppException('Failed to send password reset: ${e.toString()}');
    }
  }

  Future<UserProfile?> fetchCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final data = await _client
          .from('user_profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        return UserProfile.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ================= REGISTERED HOSPITALS =================

  /// Fetches verified, active QueueLess hospitals within radius
  Future<List<Hospital>> fetchVerifiedHospitals({
    required double userLat,
    required double userLon,
  }) async {
    try {
      final response = await _client
          .from('businesses')
          .select()
          .eq('is_active', true)
          .eq('verification_status', 'verified')
          .eq('business_type', 'hospital');

      final List<dynamic> rows = response as List<dynamic>;
      return rows
          .map((row) => Hospital.fromSupabaseBusiness(
                row: row as Map<String, dynamic>,
                userLat: userLat,
                userLon: userLon,
              ))
          .toList();
    } catch (e) {
      // Return empty list if Supabase is offline
      return [];
    }
  }

  // ================= DEPARTMENTS & SERVICES =================

  Future<List<Department>> fetchDepartments(String businessId) async {
    try {
      final data = await _client
          .from('departments')
          .select()
          .eq('business_id', businessId)
          .eq('is_active', true)
          .order('name');

      return (data as List).map((row) => Department.fromJson(row)).toList();
    } catch (e) {
      throw AppException('Failed to fetch departments: ${e.toString()}');
    }
  }

  Future<List<HospitalService>> fetchServices({
    required String businessId,
    required String departmentId,
  }) async {
    try {
      final data = await _client
          .from('services')
          .select()
          .eq('business_id', businessId)
          .eq('department_id', departmentId)
          .eq('is_active', true)
          .order('name');

      return (data as List).map((row) => HospitalService.fromJson(row)).toList();
    } catch (e) {
      throw AppException('Failed to fetch services: ${e.toString()}');
    }
  }

  Future<QueueModel?> fetchActiveQueue({
    required String businessId,
    required String serviceId,
  }) async {
    try {
      final data = await _client
          .from('queues')
          .select()
          .eq('business_id', businessId)
          .eq('service_id', serviceId)
          .eq('status', 'active')
          .maybeSingle();

      if (data != null) {
        return QueueModel.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ================= QUEUE OPERATIONS (SECURE RPCS) =================

  /// Calls `join_queue(p_queue_id, p_idempotency_key)`
  Future<QueueTicket> joinQueue({
    required String queueId,
    required String idempotencyKey,
  }) async {
    if (!isAuthenticated) {
      throw AuthException('You must be signed in to join a virtual queue.');
    }

    try {
      final res = await _client.rpc(
        'join_queue',
        params: {
          'p_queue_id': queueId,
          'p_idempotency_key': idempotencyKey,
        },
      );

      final Map<String, dynamic> result = Map<String, dynamic>.from(res as Map);
      return QueueTicket.fromJson(result);
    } catch (e) {
      throw QueueOperationException(e.toString());
    }
  }

  /// Calls `get_ticket_status(p_ticket_id)`
  Future<QueueTicket> getTicketStatus(String ticketId) async {
    try {
      final res = await _client.rpc(
        'get_ticket_status',
        params: {'p_ticket_id': ticketId},
      );

      final Map<String, dynamic> result = Map<String, dynamic>.from(res as Map);
      return QueueTicket.fromJson(result);
    } catch (e) {
      throw AppException('Failed to retrieve ticket status: ${e.toString()}');
    }
  }

  /// Calls `cancel_ticket(p_ticket_id, p_reason)`
  Future<bool> cancelTicket({
    required String ticketId,
    String? reason,
  }) async {
    try {
      final res = await _client.rpc(
        'cancel_ticket',
        params: {
          'p_ticket_id': ticketId,
          'p_reason': reason ?? 'Cancelled by customer',
        },
      );
      return res as bool;
    } catch (e) {
      throw AppException('Failed to cancel ticket: ${e.toString()}');
    }
  }

  /// Fetches historical and active tickets for current user
  Future<List<QueueTicket>> fetchUserTickets() async {
    final user = currentUser;
    if (user == null) return [];

    try {
      final data = await _client
          .from('queue_tickets')
          .select('''
            id, business_id, queue_id, customer_id, ticket_number,
            queue_position_number, status, estimated_wait_minutes,
            joined_at, called_at, serving_started_at, completed_at,
            queues(queue_name),
            businesses(name)
          ''')
          .eq('customer_id', user.id)
          .order('created_at', ascending: false);

      return (data as List).map((row) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(row);
        if (row['businesses'] != null) {
          map['hospital_name'] = row['businesses']['name'];
        }
        if (row['queues'] != null) {
          map['queue_name'] = row['queues']['queue_name'];
        }
        return QueueTicket.fromJson(map);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // ================= FAVORITES =================

  Future<List<String>> fetchFavoriteBusinessIds() async {
    final user = currentUser;
    if (user == null) return [];

    try {
      final data = await _client
          .from('favorite_hospitals')
          .select('business_id')
          .eq('user_id', user.id);

      return (data as List).map((r) => r['business_id'] as String).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> toggleFavorite({
    required String businessId,
    required bool isCurrentlyFavorite,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw AuthException('Please sign in to save favorite hospitals.');
    }

    try {
      if (isCurrentlyFavorite) {
        await _client
            .from('favorite_hospitals')
            .delete()
            .eq('user_id', user.id)
            .eq('business_id', businessId);
      } else {
        await _client.from('favorite_hospitals').insert({
          'user_id': user.id,
          'business_id': businessId,
        });
      }
    } catch (e) {
      throw AppException('Failed to update favorite: ${e.toString()}');
    }
  }
}
