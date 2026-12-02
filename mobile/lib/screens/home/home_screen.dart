import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../features/location/manual_location_sheet.dart';
import '../../providers/auth_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../services/notification_service.dart';
import '../../shared/widgets/hospital_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(locationProvider);
    final hospitalsAsync = ref.watch(hospitalListProvider);
    final activeTicket = ref.watch(activeTicketProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.local_hospital_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('QueueLess'),
          ],
        ),
        actions: [
          StreamBuilder<int>(
            stream: NotificationService().unreadCountStream,
            initialData: 0,
            builder: (context, snapshot) {
              final unread = snapshot.data ?? 0;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded),
                    onPressed: () => context.push('/notifications'),
                  ),
                  if (unread > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          unread > 9 ? '9+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => context.push('/favorites'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.refresh(hospitalListProvider);
          ref.refresh(userTicketsProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location Banner with Selector
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryLight),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.my_location_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Discovery Location', style: AppTypography.labelSmall),
                          Text(
                            locationAsync.value?.description ?? 'Detecting GPS position...',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => ManualLocationSheet(
                            onLocationSelected: (loc) {
                              ref.read(locationProvider.notifier).setManualLocation(loc);
                              ref.refresh(hospitalListProvider);
                            },
                          ),
                        );
                      },
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Search Bar
              GestureDetector(
                onTap: () => context.push('/hospitals/search'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppColors.textMuted),
                      SizedBox(width: 12),
                      Text('Search hospitals nearby...', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Active Virtual Ticket Banner (if user holds a waiting/called ticket)
              if (activeTicket != null) ...[
                const Text('Active Virtual Ticket', style: AppTypography.titleLarge),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => context.push('/tickets/tracking', extra: activeTicket.id),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeTicket.ticketNumber,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                activeTicket.hospitalName ?? 'Hospital',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${activeTicket.waitingAhead} patients ahead • Est. ${activeTicket.estimatedWaitMinutes} min',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // Nearby Hospitals Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Nearby Hospitals', style: AppTypography.titleLarge),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.map_outlined, color: AppColors.primary),
                        onPressed: () => context.push('/map'),
                        tooltip: 'View on Map',
                      ),
                      TextButton(
                        onPressed: () => context.push('/hospitals'),
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Hospital cards preview
              hospitalsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text('Failed to load hospitals: $err'),
                  ),
                ),
                data: (hospitals) {
                  if (hospitals.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text('No hospitals found in this area.'),
                      ),
                    );
                  }

                  return Column(
                    children: hospitals.take(5).map((h) {
                      return HospitalCard(
                        hospital: h,
                        onTap: () => context.push('/hospitals/details', extra: h),
                        onQueueTap: h.isQueueLessRegistered
                            ? () => context.push('/queue/departments', extra: h)
                            : null,
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) {
          setState(() => _selectedIndex = idx);
          if (idx == 1) {
            context.push('/hospitals');
          } else if (idx == 2) {
            context.push('/tickets/history');
          } else if (idx == 3) {
            context.push('/profile');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.local_hospital_outlined), selectedIcon: Icon(Icons.local_hospital), label: 'Hospitals'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number), label: 'My Tickets'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
