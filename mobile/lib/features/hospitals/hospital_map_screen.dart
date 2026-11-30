import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_colors.dart';
import '../../models/hospital.dart';
import '../../providers/hospital_provider.dart';
import '../../providers/location_provider.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/hospital_card.dart';

class HospitalMapScreen extends ConsumerStatefulWidget {
  const HospitalMapScreen({super.key});

  @override
  ConsumerState<HospitalMapScreen> createState() => _HospitalMapScreenState();
}

class _HospitalMapScreenState extends ConsumerState<HospitalMapScreen> {
  final MapController _mapController = MapController();
  Hospital? _selectedHospital;

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(locationProvider);
    final hospitalsAsync = ref.watch(hospitalListProvider);

    final userLoc = locationAsync.value ?? LocationService.fallbackLocation;
    final LatLng userCenter = LatLng(userLoc.latitude, userLoc.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospital Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            onPressed: () {
              _mapController.move(userCenter, 13.0);
            },
          ),
        ],
      ),
      body: hospitalsAsync.when(
        loading: () => const AppLoadingIndicator(message: 'Loading map markers...'),
        error: (err, _) => Center(child: Text('Error loading map: $err')),
        data: (hospitals) {
          final List<Marker> markers = [
            // User location marker
            Marker(
              point: userCenter,
              width: 50,
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 12),
                  ),
                ),
              ),
            ),
            // Hospital markers
            ...hospitals.map((h) {
              final bool isSelected = _selectedHospital?.id == h.id;
              return Marker(
                point: LatLng(h.latitude, h.longitude),
                width: 44,
                height: 44,
                child: GestureDetector(
                  onTap: () {
                    setState(() => _selectedHospital = h);
                    _mapController.move(LatLng(h.latitude, h.longitude), 14.5);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: h.isQueueLessRegistered
                          ? const Color(0xFF15803D)
                          : (isSelected ? AppColors.error : AppColors.primary),
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                      ],
                    ),
                    child: const Icon(Icons.local_hospital, color: Colors.white, size: 20),
                  ),
                ),
              );
            }),
          ];

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: userCenter,
                  initialZoom: 13.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.queueless.app',
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),

              // Selected Hospital Preview Card at Bottom
              if (_selectedHospital != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 24,
                  child: Stack(
                    children: [
                      HospitalCard(
                        hospital: _selectedHospital!,
                        onTap: () {
                          context.push('/hospitals/details', extra: _selectedHospital);
                        },
                        onQueueTap: _selectedHospital!.isQueueLessRegistered
                            ? () {
                                context.push('/queue/departments', extra: _selectedHospital);
                              }
                            : null,
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => setState(() => _selectedHospital = null),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
