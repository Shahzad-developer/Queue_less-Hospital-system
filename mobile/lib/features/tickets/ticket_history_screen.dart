import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/ticket_status_badge.dart';

class TicketHistoryScreen extends ConsumerWidget {
  const TicketHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.value == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Queue History')),
        body: AppEmptyState(
          title: 'Sign In Required',
          message: 'Please sign in to view your virtual queue history and active tickets.',
          icon: Icons.account_circle_outlined,
          action: ElevatedButton(
            onPressed: () => context.push('/login'),
            child: const Text('Sign In'),
          ),
        ),
      );
    }

    final ticketsAsync = ref.watch(userTicketsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Queue Tickets'),
      ),
      body: ticketsAsync.when(
        loading: () => const AppLoadingIndicator(message: 'Loading ticket history...'),
        error: (err, _) => AppErrorWidget(
          message: err.toString(),
          onRetry: () => ref.refresh(userTicketsProvider),
        ),
        data: (tickets) {
          if (tickets.isEmpty) {
            return AppEmptyState(
              title: 'No Tickets Yet',
              message: 'You have not joined any virtual hospital queues yet.',
              icon: Icons.confirmation_number_outlined,
              action: ElevatedButton(
                onPressed: () => context.go('/hospitals'),
                child: const Text('Discover Hospitals'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(userTicketsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ticket.isActive ? AppColors.primaryLight : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        ticket.ticketNumber,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ticket.isActive ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    title: Text(ticket.hospitalName ?? 'Hospital', style: AppTypography.titleMedium),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (ticket.queueName != null) Text(ticket.queueName!, style: AppTypography.bodyMedium),
                        Text(
                          'Joined: ${ticket.joinedAt.month}/${ticket.joinedAt.day} at ${ticket.joinedAt.hour}:${ticket.joinedAt.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    trailing: TicketStatusBadge(status: ticket.status),
                    onTap: () {
                      context.push('/tickets/tracking', extra: ticket.id);
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
