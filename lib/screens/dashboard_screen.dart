import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_colors.dart';
import '../models/message.dart';
import '../widgets/stat_card.dart';
import 'add_message_screen.dart';
import 'message_details_screen.dart';
import '../services/db_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<MailMessage> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final msgs = await DbService().getMessages();
    setState(() {
      _messages = msgs;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final total = _messages.length;
    final delivered = _messages.where((m) => m.status == 'تم التسليم').length;
    final pending = _messages.where((m) => m.status == 'قيد المعالجة').length;
    final overdue = _messages.where((m) => m.status == 'تجاوز المدة').length;

    return Scaffold(
      appBar: AppBar(title: const Text('لوحة الإحصائيات وسجل המراسلات')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildResponsiveStats(
                  constraints.maxWidth,
                  total,
                  delivered,
                  pending,
                  overdue,
                ),
                const SizedBox(height: 24),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildRecentMessages()),
                      const SizedBox(width: 16),
                      Expanded(flex: 1, child: _buildChart()),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildChart(),
                      const SizedBox(height: 24),
                      _buildRecentMessages(),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMessageScreen()),
          );
          _loadData(); // إعادة تحديث البيانات بعد إضافة رسالة
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildResponsiveStats(
    double maxWidth,
    int total,
    int delivered,
    int pending,
    int overdue,
  ) {
    final bool isSmall = maxWidth < 600;
    final double cardWidth = isSmall
        ? (maxWidth - 32 - 16) / 2
        : (maxWidth >= 900
              ? (maxWidth - 32 - 48) / 4
              : (maxWidth - 32 - 32) / 3);

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: cardWidth,
          child: StatCard(
            title: 'إجمالي الرسائل',
            value: '$total',
            icon: Icons.mail_outline,
            color: AppColors.primary,
          ),
        ),
        SizedBox(
          width: cardWidth,
          child: StatCard(
            title: 'تم التسليم',
            value: '$delivered',
            icon: Icons.check_circle_outline,
            color: AppColors.success,
          ),
        ),
        SizedBox(
          width: cardWidth,
          child: StatCard(
            title: 'قيد المعالجة',
            value: '$pending',
            icon: Icons.hourglass_empty,
            color: AppColors.warning,
          ),
        ),
        SizedBox(
          width: cardWidth,
          child: StatCard(
            title: 'متأخرة',
            value: '$overdue',
            icon: Icons.warning_amber_outlined,
            color: AppColors.error,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentMessages() {
    return Card(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'أحدث المراسلات',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                TextButton(
                  onPressed: _loadData,
                  child: const Text('تحديث القائمة'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _messages.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('لا توجد رسائل مسجلة'),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _messages.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return ListTile(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MessageDetailsScreen(message: msg),
                            ),
                          );
                          _loadData(); // تحديث القائمة لاحتمالية تغيير حالة الرسالة أو حذفها
                        },
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppColors.secondary,
                          child: const Icon(
                            Icons.mark_email_read,
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(
                          msg.sender,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'إلى: ${msg.receiver} • ${msg.category}',
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              msg.id.length > 8
                                  ? msg.id.substring(0, 8)
                                  : msg.id,
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  msg.status,
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                msg.status,
                                style: TextStyle(
                                  color: _getStatusColor(msg.status),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart() {
    int normal = _messages.where((m) => m.category == 'عادية').length;
    int official = _messages.where((m) => m.category == 'رسمية').length;
    int parcel = _messages.where((m) => m.category == 'طرد').length;
    int urgent = _messages.where((m) => m.category == 'مستعجلة').length;

    bool hasData = normal > 0 || official > 0 || parcel > 0 || urgent > 0;

    return Card(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'إحصائيات الأصناف',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: !hasData
                  ? const Center(child: Text('لا توجد بيانات'))
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: [
                          if (normal > 0)
                            PieChartSectionData(
                              color: AppColors.primary,
                              value: normal.toDouble(),
                              title: '$normal عادية',
                              radius: 50,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          if (official > 0)
                            PieChartSectionData(
                              color: AppColors.success,
                              value: official.toDouble(),
                              title: '$official رسمية',
                              radius: 50,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          if (parcel > 0)
                            PieChartSectionData(
                              color: AppColors.warning,
                              value: parcel.toDouble(),
                              title: '$parcel طرد',
                              radius: 50,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          if (urgent > 0)
                            PieChartSectionData(
                              color: AppColors.error,
                              value: urgent.toDouble(),
                              title: '$urgent مستعجلة',
                              radius: 50,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'تم التسليم':
        return AppColors.success;
      case 'قيد المعالجة':
        return AppColors.warning;
      case 'تجاوز المدة':
        return AppColors.error;
      default:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }
}
