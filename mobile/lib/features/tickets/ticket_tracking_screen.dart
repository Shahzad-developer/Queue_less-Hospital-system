import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/queue_ticket.dart';
import '../../providers/ticket_provider.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/ticket_status_badge.dart';

class TicketTrackingScreen extends ConsumerStatefulWidget {
  final String ticketId;

  const TicketTrackingScreen({super.key, required this.ticketId});

  @override
  ConsumerState<TicketTrackingScreen> createState() => _TicketTrackingScreenState();
}

class _TicketTrackingScreenState extends ConsumerState<TicketTrackingScreen> {
  Timer? _pollingTimer;
  bool _isCancelling = false;

  @override
  void initState() {
    super.initState();
    // Auto-refresh fallback every 15 seconds
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      ref.invalidate(ticketDetailProvider(widget.ticketId));
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleCancelTicket(QueueTicket ticket) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Virtual Ticket?'),
        content: Text('Are you sure you want to cancel ticket ${ticket.ticketNumber}? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep Ticket')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Cancel Ticket'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isCancelling = true);
    final repo = ref.read(queueRepositoryProvider);

    try {
      await repo.cancelTicket(ticketId: ticket.id);
      if (mounted) {
        ref.invalidate(ticketDetailProvider(widget.ticketId));
        ref.invalidate(userTicketsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket successfully cancelled.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(ticketDetailProvider(widget.ticketId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Queue Tracking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.refresh(ticketDetailProvider(widget.ticketId)),
          ),
        ],
      ),
      body: ticketAsync.when(
        loading: () => const AppLoadingIndicator(message: 'Retrieving live queue position...'),
        error: (err, _) => AppErrorWidget(
          message: err.toString(),
          onRetry: () => ref.refresh(ticketDetailProvider(widget.ticketId)),
        ),
        data: (ticket) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Status Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: AppColors.primaryLight, width: 1.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        TicketStatusBadge(status: ticket.status),
                        const SizedBox(height: 16),
                        const Text('Your Ticket Number', style: AppTypography.labelSmall),
                        const SizedBox(height: 4),
                        Text(
                          ticket.ticketNumber,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ticket.hospitalName ?? 'Hospital',
                          style: AppTypography.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        if (ticket.queueName != null) ...[
                          const SizedBox(height: 2),
                          Text(ticket.queueName!, style: AppTypography.bodyMedium),
                        ],
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                const Text('Patients Ahead', style: AppTypography.labelSmall),
                                const SizedBox(height: 4),
                                Text(
                                  ticket.status == TicketStatus.waiting
                                      ? '${ticket.waitingAhead}'
                                      : '-',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            Container(width: 1, height: 40, color: AppColors.border),
                            Column(
                              children: [
                                const Text('Estimated Wait', style: AppTypography.labelSmall),
                                const SizedBox(height: 4),
                                Text(
                                  ticket.status == TicketStatus.waiting
                                      ? '~${ticket.estimatedWaitMinutes} min'
                                      : '-',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (ticket.counterName != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E7FF), // Indigo 100
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.meeting_room_rounded, color: Color(0xFF4338CA), size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Assigned to ${ticket.counterName}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4338CA)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Live Guidance Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ticket.status == TicketStatus.called
                              ? 'Your turn has been called! Please proceed to the assigned counter desk immediately.'
                              : ticket.status == TicketStatus.serving
                                  ? 'You are currently being served at the desk.'
                                  : 'Stay in the area. We will notify you when only 2-3 patients remain ahead of you.',
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Cancel Ticket Button (only enabled if waiting or called)
                if (ticket.status == TicketStatus.waiting || ticket.status == TicketStatus.called)
                  OutlinedButton(
                    onPressed: _isCancelling ? null : () => _handleCancelTicket(ticket),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                    child: _isCancelling
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: AppColors.error, strokeWidth: 2),
                          )
                        : const Text('Cancel This Ticket'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
