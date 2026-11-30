import 'package:uuid/uuid.dart';
import '../models/department.dart';
import '../models/queue.dart';
import '../models/queue_ticket.dart';
import '../models/service.dart';
import '../services/supabase_service.dart';

class QueueRepository {
  final SupabaseService _supabaseService;
  final Uuid _uuid = const Uuid();

  QueueRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  Future<List<Department>> getDepartments(String businessId) async {
    return await _supabaseService.fetchDepartments(businessId);
  }

  Future<List<HospitalService>> getServices({
    required String businessId,
    required String departmentId,
  }) async {
    return await _supabaseService.fetchServices(
      businessId: businessId,
      departmentId: departmentId,
    );
  }

  Future<QueueModel?> getActiveQueue({
    required String businessId,
    required String serviceId,
  }) async {
    return await _supabaseService.fetchActiveQueue(
      businessId: businessId,
      serviceId: serviceId,
    );
  }

  Future<QueueTicket> joinQueue({
    required String queueId,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ?? _uuid.v4();
    return await _supabaseService.joinQueue(
      queueId: queueId,
      idempotencyKey: key,
    );
  }

  Future<QueueTicket> getTicketStatus(String ticketId) async {
    return await _supabaseService.getTicketStatus(ticketId);
  }

  Future<bool> cancelTicket({
    required String ticketId,
    String? reason,
  }) async {
    return await _supabaseService.cancelTicket(
      ticketId: ticketId,
      reason: reason,
    );
  }

  Future<List<QueueTicket>> getUserTickets() async {
    return await _supabaseService.fetchUserTickets();
  }
}
