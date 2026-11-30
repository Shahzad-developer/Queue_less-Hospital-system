import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/queue_ticket.dart';
import '../repositories/queue_repository.dart';

final queueRepositoryProvider = Provider<QueueRepository>((ref) {
  return QueueRepository();
});

// User tickets provider
final userTicketsProvider = FutureProvider<List<QueueTicket>>((ref) async {
  final repo = ref.watch(queueRepositoryProvider);
  return await repo.getUserTickets();
});

// Currently active ticket (if any)
final activeTicketProvider = Provider<QueueTicket?>((ref) {
  final ticketsAsync = ref.watch(userTicketsProvider);
  final tickets = ticketsAsync.value ?? [];
  try {
    return tickets.firstWhere((t) => t.isActive);
  } catch (_) {
    return null;
  }
});

// Specific ticket status polling / realtime provider
final ticketDetailProvider = FutureProvider.family<QueueTicket, String>((ref, ticketId) async {
  final repo = ref.watch(queueRepositoryProvider);
  return await repo.getTicketStatus(ticketId);
});
