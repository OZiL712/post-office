import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'dashboard_screen.dart';
import 'add_message_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import 'developer_screen.dart';
import '../services/db_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final office = DbService().currentOffice;
    return Scaffold(
      appBar: AppBar(
        title: Text('القائمة الرئيسية - ${office?.name ?? "المكتب"}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: () {
              DbService().currentOffice = null;
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
            tooltip: 'خروج',
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 2 : 1,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 24,
              crossAxisSpacing: 24,
              childAspectRatio: 1.5,
              children: [
                _buildMenuButton(context, 'لوحة التحكم والإحصائيات', Icons.dashboard, AppColors.primary, () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
                }),
                _buildMenuButton(context, 'إضافة رسالة جديدة', Icons.add_to_photos, AppColors.success, () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AddMessageScreen()));
                }),
                _buildMenuButton(context, 'سجل وإدارة المراسلات', Icons.list_alt, AppColors.warning, () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
                }),
                _buildMenuButton(context, 'إعدادات المكتب', Icons.settings, Theme.of(context).colorScheme.onSurfaceVariant, () {
                   Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                }),
                _buildMenuButton(context, 'المطور', Icons.code_rounded, AppColors.info, () {
                   Navigator.push(context, MaterialPageRoute(builder: (context) => const DeveloperScreen()));
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 64, color: color),
            ),
            const SizedBox(height: 16),
            Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
          ],
        ),
      ),
    );
  }
}
