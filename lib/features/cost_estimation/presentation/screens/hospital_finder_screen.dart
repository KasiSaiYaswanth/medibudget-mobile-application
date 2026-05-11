import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:ui';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared/providers/location_provider.dart';
import '../providers/hospital_notifier.dart';
import '../../domain/models/hospital_model.dart';

class HospitalFinderScreen extends ConsumerStatefulWidget {
  const HospitalFinderScreen({super.key});

  @override
  ConsumerState<HospitalFinderScreen> createState() => _HospitalFinderScreenState();
}

class _HospitalFinderScreenState extends ConsumerState<HospitalFinderScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(hospitalLocatorProvider.notifier).fetchHospitals());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openGoogleMaps(double lat, double lng) async {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _makePhoneCall(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final url = Uri.parse('tel:$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hospitalLocatorProvider);
    final location = ref.watch(locationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Custom Dark Palette from AppColors
    final bgColor = isDark ? AppColors.hospitalBackground : AppColors.grey50;
    final surfaceColor = isDark ? AppColors.hospitalSurface : Colors.white;
    final accentBlue = AppColors.hospitalAccentBlue;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // ── Map Background ──
          Positioned.fill(
            child: _buildMap(location, state, isDark),
          ),

          // ── Header Overlay ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  _buildHeader(context, surfaceColor, isDark),
                  const SizedBox(height: 12),
                  _buildSearchAndFilters(state, surfaceColor, accentBlue, isDark),
                ],
              ),
            ),
          ),

          // ── Bottom Sheet (Hospital List) ──
          _buildDraggableList(state, location, bgColor, surfaceColor, accentBlue, isDark),

          // ── Refresh Button ──
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).size.height * 0.4 + 16,
            child: FloatingActionButton(
              onPressed: () => ref.read(hospitalLocatorProvider.notifier).fetchHospitals(),
              backgroundColor: accentBlue,
              child: state.isLoading 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.my_location_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(LocationState location, HospitalLocatorState state, bool isDark) {
    final center = location.position != null 
        ? LatLng(location.position!.latitude, location.position!.longitude)
        : const LatLng(12.9716, 77.5946); // Default fallback

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14.0,
      ),
      children: [
        TileLayer(
          urlTemplate: isDark 
            ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
            : 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.medibudget.mobile',
        ),
        MarkerLayer(
          markers: [
            // User Location Marker
            if (location.position != null)
              Marker(
                point: center,
                width: 40,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                  ),
                ),
              ),
            // Hospital Markers
            ...state.hospitals.map((h) => Marker(
              point: LatLng(h.latitude, h.longitude),
              width: 45,
              height: 45,
              child: GestureDetector(
                onTap: () {
                  _mapController.move(LatLng(h.latitude, h.longitude), 16.0);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: h.hasEmergency ? Colors.red : Colors.blue,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(0, 2))],
                  ),
                  child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 20),
                ),
              ),
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Color surfaceColor, bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: surfaceColor.withOpacity(0.8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: isDark ? Colors.white : Colors.black),
              ),
              const Expanded(
                child: Text(
                  'Emergency Locator',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.redAccent,
                child: Icon(Icons.sos_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters(HospitalLocatorState state, Color surfaceColor, Color accentBlue, bool isDark) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: surfaceColor.withOpacity(0.8),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => ref.read(hospitalLocatorProvider.notifier).updateSearch(val),
                decoration: InputDecoration(
                  hintText: 'Search hospitals, clinics...',
                  border: InputBorder.none,
                  icon: Icon(Icons.search_rounded, color: isDark ? Colors.white54 : Colors.black38),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: 'Hospitals',
                isSelected: state.activeFilters.contains('healthcare.hospital'),
                onTap: () => ref.read(hospitalLocatorProvider.notifier).toggleFilter('healthcare.hospital'),
                activeColor: accentBlue,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Clinics',
                isSelected: state.activeFilters.contains('healthcare.clinic'),
                onTap: () => ref.read(hospitalLocatorProvider.notifier).toggleFilter('healthcare.clinic'),
                activeColor: accentBlue,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Pharmacies',
                isSelected: state.activeFilters.contains('healthcare.pharmacy'),
                onTap: () => ref.read(hospitalLocatorProvider.notifier).toggleFilter('healthcare.pharmacy'),
                activeColor: Colors.greenAccent[700]!,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDraggableList(HospitalLocatorState state, LocationState location, Color bgColor, Color surfaceColor, Color accentBlue, bool isDark) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.2,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, -2))],
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.black12, borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.isLoading ? 'Searching...' : '${state.hospitals.length} Found Nearby',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text('Filters', style: TextStyle(color: accentBlue)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.isLoading 
                  ? _buildSkeletons()
                  : state.error != null && state.hospitals.isEmpty
                    ? _buildErrorState(state.error!, isDark)
                    : _buildHospitalList(state, scrollController, accentBlue, isDark),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHospitalList(HospitalLocatorState state, ScrollController controller, Color accentBlue, bool isDark) {
    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      itemCount: state.hospitals.length,
      itemBuilder: (context, index) {
        final hospital = state.hospitals[index];
        return _HospitalCard(
          hospital: hospital,
          isDark: isDark,
          accentColor: accentBlue,
          onCall: () => _makePhoneCall(hospital.phoneNumber),
          onNavigate: () => _openGoogleMaps(hospital.latitude, hospital.longitude),
        );
      },
    );
  }

  Widget _buildSkeletons() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 5,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 120,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off_rounded, size: 64, color: isDark ? Colors.white24 : Colors.black12),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => ref.read(hospitalLocatorProvider.notifier).fetchHospitals(),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color activeColor;
  final bool isDark;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.activeColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : (isDark ? AppColors.hospitalCard : Colors.white),
          borderRadius: BorderRadius.circular(15),
          boxShadow: isSelected ? [BoxShadow(color: activeColor.withOpacity(0.3), blurRadius: 10)] : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black54),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _HospitalCard extends StatelessWidget {
  final Hospital hospital;
  final bool isDark;
  final Color accentColor;
  final VoidCallback onCall;
  final VoidCallback onNavigate;

  const _HospitalCard({
    required this.hospital,
    required this.isDark,
    required this.accentColor,
    required this.onCall,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.hospitalCard : Colors.white;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(Icons.apartment_rounded, color: accentColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hospital.name,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hospital.address,
                        style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black54),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _Badge(
                  icon: Icons.directions_walk_rounded,
                  label: hospital.distanceInKm != null 
                    ? '${hospital.distanceInKm!.toStringAsFixed(1)} km' 
                    : 'Unknown',
                  color: Colors.orange,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                if (hospital.hasEmergency)
                  _Badge(
                    icon: Icons.emergency_rounded,
                    label: '24/7 Emergency',
                    color: Colors.redAccent,
                    isDark: isDark,
                  )
                else
                   _Badge(
                    icon: Icons.info_outline_rounded,
                    label: hospital.type,
                    color: Colors.blueAccent,
                    isDark: isDark,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCall,
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: const Text('Call'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentColor,
                      side: BorderSide(color: accentColor.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onNavigate,
                    icon: const Icon(Icons.directions_rounded, size: 18),
                    label: const Text('Navigate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  const _Badge({required this.icon, required this.label, required this.color, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
