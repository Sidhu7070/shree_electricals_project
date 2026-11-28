import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:estimation/models/bill_model.dart';
import 'package:estimation/models/note_model.dart';
import 'package:estimation/models/project_model.dart';
import 'package:estimation/services/auth_service.dart';
import 'package:estimation/screens/dashboard_screen.dart';
import 'package:estimation/screens/notes_screen.dart';
import 'package:estimation/screens/bill_archive_screen.dart';
import 'package:estimation/screens/login_screen.dart';
import 'package:estimation/screens/analytics_screen.dart';
import 'package:estimation/utils/color_theme.dart';

class ShreeDashboardScreen extends StatefulWidget {
  const ShreeDashboardScreen({super.key});

  @override
  State<ShreeDashboardScreen> createState() => _ShreeDashboardScreenState();
}

class _ShreeDashboardScreenState extends State<ShreeDashboardScreen> {
  int _currentIndex = 0;

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          "Sign Out",
          style: TextStyle(color: appTextPrimary, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          "Are you sure you want to sign out of Shree Electricals?",
          style: TextStyle(color: appTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: appRed),
            onPressed: () async {
              await AuthService.logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text("Sign Out"),
          ),
        ],
      ),
    );
  }

  Widget _buildMainMenuView() {
    final user = AuthService.currentUser;
    final projectsCount = Hive.box<Project>('projects').length;
    final notesCount = Hive.box<AppNote>('app_notes').length;
    final billsCount = Hive.box<SavedBill>('saved_bills').length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user != null ? "SIGNED IN AS ${user.toUpperCase()}" : "SHREE ELECTRICALS",
                      style: const TextStyle(
                        color: appPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      "Shree Electricals",
                      style: TextStyle(
                        color: appTextPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
                IconButton.outlined(
                  tooltip: "Sign Out",
                  style: IconButton.styleFrom(
                    side: const BorderSide(color: appBorder),
                    backgroundColor: appSurface,
                  ),
                  icon: const Icon(Icons.logout_rounded, color: appRed, size: 20),
                  onPressed: _showLogoutConfirmation,
                ),
              ],
            ),
            const SizedBox(height: 22),
            Expanded(
              child: ListView(
                children: [
                  _buildMenuCard(
                    title: "Manager",
                    subtitle: "Manage customer profiles, estimates & bills",
                    badge: "$projectsCount active",
                    icon: Icons.folder_shared_outlined,
                    color: appPrimary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DashboardScreen()),
                    ).then((_) => setState(() {})),
                  ),
                  const SizedBox(height: 14),
                  _buildMenuCard(
                    title: "Quick Notes",
                    subtitle: "Site details, measurements & reminders",
                    badge: "$notesCount saved",
                    icon: Icons.note_alt_outlined,
                    color: appAmber,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const NotesScreen()),
                    ).then((_) => setState(() {})),
                  ),
                  const SizedBox(height: 14),
                  _buildMenuCard(
                    title: "Bill Archives",
                    subtitle: "Review & share past generated PDFs",
                    badge: "$billsCount bills",
                    icon: Icons.receipt_long_outlined,
                    color: appGreen,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BillArchiveScreen()),
                    ).then((_) => setState(() {})),
                  ),
                ],
              ),
            ),
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 8, bottom: 4),
                child: Text(
                  "Owner: Kuldip Patole",
                  style: TextStyle(
                    color: appTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String subtitle,
    required String badge,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: appSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: appBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: appTextPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: appTextSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: appTextSecondary),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildMainMenuView(),
          const AnalyticsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: appSurface,
        indicatorColor: appPrimary.withOpacity(0.12),
        elevation: 0,
        height: 68,
        onDestinationSelected: (index) {
          if (_currentIndex != index) {
            setState(() => _currentIndex = index);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: appPrimary),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded, color: appPrimary),
            label: "Statistics",
          ),
        ],
      ),
    );
  }
}
