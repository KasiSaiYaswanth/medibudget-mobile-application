import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/services/hospital_service.dart';
import '../../../../core/shared/providers/location_provider.dart';
import 'package:medibudget/features/cost_estimation/domain/models/hospital_model.dart';
import 'package:medibudget/features/emergency/presentation/providers/emergency_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// MediBudget — Emergency Mode Screen
class EmergencyModeScreen extends ConsumerStatefulWidget {
  const EmergencyModeScreen({super.key});

  @override
  ConsumerState<EmergencyModeScreen> createState() => _EmergencyModeScreenState();
}

class _EmergencyModeScreenState extends ConsumerState<EmergencyModeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
       vsync: this,
       duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark slate
      appBar: AppBar(
        title: const Text('Emergency Assistance', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.error,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // ── Big SOS Button ──
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) => Container(
                      width: 200 + (_pulseController.value * 40),
                      height: 200 + (_pulseController.value * 40),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.error.withOpacity(0.15),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onLongPress: () async {
                       final pos = ref.read(locationProvider).position;
                       if (pos != null) {
                         await ref.read(hospitalServiceProvider).logEmergency(
                           latitude: pos.latitude,
                           longitude: pos.longitude,
                         );
                         if (!context.mounted) return;
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SOS Signal Sent to Nearby Hospitals')));
                       }
                    },
                    child: Container(
                      width: 160, height: 160,
                      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFFEF4444), Color(0xFF991B1B)])),
                      child: const Center(child: Text('SOS', style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900))),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('Long press for 2 seconds to signal nearby hospitals', style: TextStyle(color: Colors.grey, fontSize: 12)),

            const SizedBox(height: 48),

            // ── Quick Actions ──
            Row(
              children: [
                Expanded(
                  child: _EmergencyAction(
                    icon: Icons.phone_callback_rounded,
                    label: 'Call 112',
                    onTap: () => launchUrl(Uri.parse('tel:112')),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _EmergencyAction(
                    icon: Icons.airport_shuttle_rounded,
                    label: 'Call Ambulance',
                    onTap: () => launchUrl(Uri.parse('tel:102')), // Common ambulance number in India
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // ── Nearby Hospitals ──
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Nearby Emergency Centers', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            ref.watch(emergencyHospitalsProvider).when(
              data: (hospitals) {
                if (hospitals.isEmpty) {
                  return const Text('No emergency centers found nearby.', style: TextStyle(color: Colors.grey));
                }
                return Column(
                  children: hospitals.take(3).map((Hospital h) {
                    final double? dist = h.distanceInKm;
                    final String? phone = h.phoneNumber;
                    return _HospitalEmergencyCard(
                      name: h.name,
                      distance: dist != null ? '${dist.toStringAsFixed(1)} km' : 'Unknown',
                      phone: phone ?? 'N/A',
                      onNavigate: () async {
                        final url = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${h.latitude},${h.longitude}&travelmode=driving');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url);
                        }
                      },
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, __) => Text('Error: $e', style: const TextStyle(color: Colors.red)),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _EmergencyAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _EmergencyAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.1))),
        child: Column(
          children: [
            Icon(icon, color: Colors.redAccent, size: 32),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _HospitalEmergencyCard extends StatelessWidget {
  final String name, distance, phone;
  final VoidCallback onNavigate;
  const _HospitalEmergencyCard({required this.name, required this.distance, required this.phone, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.local_hospital_rounded, color: Colors.redAccent)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text('$distance • $phone', style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.navigation_outlined, color: AppColors.primary),
            onPressed: onNavigate,
          ),
          IconButton(
            icon: const Icon(Icons.call, color: AppColors.success), 
            onPressed: () {
              if (phone != 'N/A') {
                launchUrl(Uri.parse('tel:$phone'));
              }
            }
          ),
        ],
      ),
    );
  }
}
