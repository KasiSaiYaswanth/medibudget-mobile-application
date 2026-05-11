import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/config/router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:medibudget/features/reports/presentation/providers/reports_provider.dart';
import '../../../medicine_scanner/presentation/providers/medicine_provider.dart';

/// MediBudget — Home Dashboard Screen
/// Premium dashboard with greeting, quick actions grid, and recent activity
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 👋';
    if (hour < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Gradient Header ──
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Brand Logo
                    Image.asset(
                      'assets/images/logo_brand.png',
                      height: 32,
                      fit: BoxFit.contain,
                    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.2),
                    const SizedBox(height: 16),
                    // Greeting & User Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getGreeting(),
                              style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.w500),
                            ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideX(begin: -0.2),
                            const SizedBox(height: 4),
                            Text(
                              user?.fullName ?? 'Healthy User',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5),
                            ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.1),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => context.push(AppRoutes.notifications),
                              icon: const Icon(Icons.notifications_active_outlined, color: Colors.white),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => context.go(AppRoutes.profile),
                              child: Hero(
                                tag: 'profile_avatar',
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryLight,
                                      shape: BoxShape.circle,
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: user?.avatarUrl != null
                                        ? CachedNetworkImage(
                                            imageUrl: user!.avatarUrl!,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                                            errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.white),
                                          )
                                        : Center(
                                            child: Text(
                                              user?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ).animate().scale(delay: 300.ms, curve: Curves.elasticOut),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),

          // ── Quick Actions ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
              child: Text(
                AppStrings.quickActions,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              delegate: SliverChildListDelegate([
                _QuickActionCard(icon: Icons.psychology_rounded, label: 'Symptom AI', color: const Color(0xFF6366F1), onTap: () => context.push(AppRoutes.symptomInput)),
                _QuickActionCard(icon: Icons.calculate_rounded, label: 'Cost Est.', color: const Color(0xFF10B981), onTap: () => context.push(AppRoutes.costEstimation)),
                _QuickActionCard(icon: Icons.qr_code_scanner_rounded, label: 'MediScan', color: const Color(0xFFF43F5E), onTap: () => context.push(AppRoutes.medicineScanner)),
                _QuickActionCard(icon: Icons.local_hospital_rounded, label: 'Hospitals', color: const Color(0xFF0EA5E9), onTap: () => context.push(AppRoutes.hospitalFinder)),
                _QuickActionCard(icon: Icons.shield_rounded, label: 'Insurance', color: const Color(0xFFF59E0B), onTap: () => context.push(AppRoutes.insuranceCalculator)),
                _QuickActionCard(icon: Icons.account_balance_rounded, label: 'Schemes', color: const Color(0xFF8B5CF6), onTap: () => context.push(AppRoutes.govtSchemes)),
                _QuickActionCard(icon: Icons.emergency_rounded, label: 'Emergency', color: const Color(0xFFDC2626), onTap: () => context.push(AppRoutes.emergencyMode)),
                _QuickActionCard(icon: Icons.history_rounded, label: 'History', color: const Color(0xFF64748B), onTap: () => context.go(AppRoutes.reports)),
              ]),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
            ),
          ),

          // ── Health Status Card (WOW Factor) ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: GestureDetector(
                onTap: () => context.push(AppRoutes.securitySettings),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark 
                        ? [AppColors.secondaryBackgroundDark, AppColors.backgroundDark] 
                        : [AppColors.secondaryBackgroundLight, AppColors.surfaceLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.primary.withOpacity(0.1)),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.success.withOpacity(0.15), shape: BoxShape.circle),
                        child: const Icon(Icons.verified_user_rounded, color: AppColors.success, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Medical Security Base', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                            const SizedBox(height: 2),
                            Text('All systems secure and ready.', style: TextStyle(fontSize: 13, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Recent Activity ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(AppStrings.recentActivity, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Consumer(
                builder: (context, ref, _) {
                  final reportsAsync = ref.watch(medicalReportsProvider);
                  final scansAsync = ref.watch(scanHistoryListProvider);

                  return reportsAsync.when(
                    data: (reports) => scansAsync.when(
                      data: (scans) {
                        // Combine and sort by date
                        final List<Map<String, dynamic>> combined = [
                          ...reports.map((r) => {'title': r.title, 'date': r.date, 'type': 'report'}),
                          ...scans.map((s) => {'title': 'Scanned: ${s.medicineName}', 'date': s.scannedAt, 'type': 'scan'}),
                        ];
                        combined.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

                        if (combined.isEmpty) {
                          return AppCard(
                            variant: AppCardVariant.outlined,
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(color: isDark ? AppColors.surfaceDark : AppColors.secondaryBackgroundLight, shape: BoxShape.circle),
                                  child: Icon(Icons.history_rounded, size: 40, color: isDark ? AppColors.grey600 : AppColors.grey300),
                                ),
                                const SizedBox(height: 16),
                                Text('Your health journey starts here', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                                const SizedBox(height: 6),
                                Text('Perform a search or scan to see history.', style: TextStyle(fontSize: 14, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight), textAlign: TextAlign.center),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: combined.take(3).map((activity) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AppCard(
                              variant: AppCardVariant.outlined,
                              onTap: () => activity['type'] == 'report' 
                                  ? context.push(AppRoutes.reports) 
                                  : context.push(AppRoutes.medicineScanHistory),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: (activity['type'] == 'report' ? AppColors.primary : AppColors.secondary).withOpacity(0.1), 
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      activity['type'] == 'report' ? Icons.description_outlined : Icons.qr_code_scanner_rounded, 
                                      color: activity['type'] == 'report' ? AppColors.primary : AppColors.secondary, 
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(activity['title'], style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                                        Text(
                                          '${(activity['date'] as DateTime).day}/${(activity['date'] as DateTime).month}/${(activity['date'] as DateTime).year}', 
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                                ],
                              ),
                            ),
                          )).toList(),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, __) => Text('Error: $e'),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, __) => Text('Error: $e'),
                  );
                },
              ),
            ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.95, 0.95)),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3), width: 1.5),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}
