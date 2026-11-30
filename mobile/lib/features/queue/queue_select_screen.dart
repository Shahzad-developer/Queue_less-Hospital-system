import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/department.dart';
import '../../models/hospital.dart';
import '../../models/queue.dart';
import '../../models/service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';

class QueueSelectScreen extends ConsumerStatefulWidget {
  final Hospital hospital;
  final Department department;
  final HospitalService service;

  const QueueSelectScreen({
    super.key,
    required this.hospital,
    required this.department,
    required this.service,
  });

  @override
  ConsumerState<QueueSelectScreen> createState() => _QueueSelectScreenState();
}

class _QueueSelectScreenState extends ConsumerState<QueueSelectScreen> {
  late Future<QueueModel?> _queueFuture;
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(queueRepositoryProvider);
    _queueFuture = repo.getActiveQueue(
      businessId: widget.hospital.queueLessBusinessId ?? widget.hospital.id,
      serviceId: widget.service.id,
    );
  }

  Future<void> _handleJoinQueue(QueueModel queue) async {
    final authState = ref.read(authProvider);
    if (authState.value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to join a virtual queue.')),
      );
      context.push('/login');
      return;
    }

    setState(() => _isJoining = true);
    final repo = ref.read(queueRepositoryProvider);

    try {
      final ticket = await repo.joinQueue(queueId: queue.id);
      if (mounted) {
        ref.invalidate(userTicketsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Joined Queue! Your ticket is ${ticket.ticketNumber}'),
            backgroundColor: const Color(0xFF15803D),
          ),
        );
        context.go('/tickets/tracking', extra: ticket.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Queue Join')),
      body: FutureBuilder<QueueModel?>(
        future: _queueFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingIndicator(message: 'Checking queue status...');
          }
          if (snapshot.hasError) {
            return AppErrorWidget(message: snapshot.error.toString());
          }

          final queue = snapshot.data;
          if (queue == null || !queue.isActive) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.pause_circle_outline, size: 54, color: AppColors.warning),
                    const SizedBox(height: 16),
                    const Text('Queue Currently Paused or Closed', style: AppTypography.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'The virtual queue for ${widget.service.name} is currently not accepting new patients.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.hospital.name, style: AppTypography.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.department.name} • ${widget.service.name}',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Estimated Waiting Time:', style: AppTypography.bodyMedium),
                            Text('~${queue.averageServiceMinutes} min / patient',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Daily Queue Prefix:', style: AppTypography.bodyMedium),
                            Text(queue.prefix, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Queue Status:', style: AppTypography.bodyMedium),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(
                                  color: Color(0xFF15803D),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'By joining this queue, an atomic ticket will be reserved for you. You will receive updates as your turn approaches.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isJoining ? null : () => _handleJoinQueue(queue),
                  child: _isJoining
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Confirm and Join Queue'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
