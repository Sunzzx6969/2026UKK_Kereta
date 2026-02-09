import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ukk2026/views/Admin/finance_report_view.dart';
import 'package:ukk2026/views/Admin/manage_schdule_view.dart';
import '../../providers/auth_provider.dart';
import 'universal_crud_view.dart';
import 'admin_profile_view.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../utils/app_colors.dart';

class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).currentUser;
    final displayName = user?.namaLengkap ?? "Petugas";

    return GradientScaffold(
      body: Column(
        children: [
          // HEADER (APPBAR CUSTOM)
          Container(
            padding: const EdgeInsets.only(
              top: 50,
              left: 24,
              right: 24,
              bottom: 30,
            ),
            width: double.infinity,
            decoration: const BoxDecoration(
              // Transparent to let GradientScaffold show through
              color: Colors.transparent,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Dashboard Admin",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    // TOMBOL PROFIL
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (c) => const AdminProfileView(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  "Halo, $displayName",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Kelola data sistem tiket",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // LIST MENU
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              children: [
                // DATA KERETA
                _buildMenuTile(
                  context,
                  title: "Data Kereta",
                  subtitle: "Kelola master data kereta api",
                  icon: Icons.train,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => const UniversalCrudView(),
                    ),
                  ),
                ),

                // JADWAL
                _buildMenuTile(
                  context,
                  title: "Jadwal Kereta",
                  subtitle: "Atur rute dan waktu keberangkatan",
                  icon: Icons.calendar_month,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (c) => const ManageScheduleView(),
                    ),
                  ),
                ),

                // LAPORAN
                _buildMenuTile(
                  context,
                  title: "Laporan Transaksi",
                  subtitle: "Lihat history & rekap pemasukan",
                  icon: Icons.bar_chart,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (c) => const AdminReportView()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET HELPER: MENU TILE (Navy/Orange Theme)
  Widget _buildMenuTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    // Styles matching HomeView cards
    const Color bgCard = Colors.white;
    const Color iconColor = AppColors.accentOrange;
    const Color titleColor = AppColors.primaryNavy;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: iconColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
