import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../main.dart'; 

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final office = DbService().currentOffice;
    
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات المكتب والنظام')),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: appThemeMode,
        builder: (context, currentMode, _) {
          final isDark = currentMode == ThemeMode.dark;
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              const Text('معلومات المكتب الحالي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.business),
                      title: Text('اسم المكتب: ${office?.name ?? ""}'),
                      subtitle: Text('الموقع المعتمد: ${office?.location ?? ""}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: Text('المدير المسؤول: ${office?.manager ?? "غير محدد"}'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text('إعدادات المظهر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                child: SwitchListTile(
                  title: const Text('الوضع الداكن (Dark Mode)'),
                  subtitle: const Text('تفعيل وإلغاء تطبيق الوضع المظلم المريح للعين'),
                  secondary: const Icon(Icons.dark_mode),
                  value: isDark,
                  onChanged: (val) {
                    appThemeMode.value = val ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
              ),
            ],
          );
        }
      ),
    );
  }
}
