import 'package:flutter/material.dart';
import '../models/message.dart';
import '../services/db_service.dart';
import '../theme/app_colors.dart';

class MessageDetailsScreen extends StatefulWidget {
  final MailMessage message;

  const MessageDetailsScreen({super.key, required this.message});

  @override
  State<MessageDetailsScreen> createState() => _MessageDetailsScreenState();
}

class _MessageDetailsScreenState extends State<MessageDetailsScreen> {
  late MailMessage _currentMessage;

  @override
  void initState() {
    super.initState();
    _currentMessage = widget.message;
  }

  void _markAsDelivered() async {
    await DbService().updateMessageStatus(_currentMessage.id, 'تم التسليم');
    setState(() {
      _currentMessage = MailMessage(
        id: _currentMessage.id,
        sender: _currentMessage.sender,
        senderPhone: _currentMessage.senderPhone,
        receiver: _currentMessage.receiver,
        receiverPhone: _currentMessage.receiverPhone,
        receiverAddress: _currentMessage.receiverAddress,
        status: 'تم التسليم',
        category: _currentMessage.category,
        date: _currentMessage.date,
        expectedDate: _currentMessage.expectedDate,
        notes: _currentMessage.notes,
      );
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث حالة الرسالة لتصبح: تم التسليم.')));
    }
  }

  void _deleteMessage() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الرسالة'),
        content: const Text('هل أنت متأكد من رغبتك في حذف هذه الرسالة نهائياً من النظام؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await DbService().deleteMessage(_currentMessage.id);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف الرسالة بنجاح')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تفاصيل الرسالة ${_currentMessage.id.length > 8 ? _currentMessage.id.substring(0,8) : _currentMessage.id}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _deleteMessage,
            tooltip: 'حذف الرسالة',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _getStatusColor(_currentMessage.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _getStatusColor(_currentMessage.status).withOpacity(0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('الحالة الحالية', style: TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(_currentMessage.status, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _getStatusColor(_currentMessage.status))),
                    ],
                  ),
                  Icon(_getStatusIcon(_currentMessage.status), size: 48, color: _getStatusColor(_currentMessage.status)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildDetailCard('معلومات وتاريخ الإرسال', Icons.calendar_today, [
              _DetailRow('رقم التتبع الكامل:', _currentMessage.id),
              _DetailRow('التصنيف:', _currentMessage.category),
              _DetailRow('تاريخ التسجيل:', '${_currentMessage.date.year}-${_currentMessage.date.month.toString().padLeft(2, '0')}-${_currentMessage.date.day.toString().padLeft(2, '0')}'),
              _DetailRow('تاريخ التسليم المتوقع:', '${_currentMessage.expectedDate.year}-${_currentMessage.expectedDate.month.toString().padLeft(2, '0')}-${_currentMessage.expectedDate.day.toString().padLeft(2, '0')}'),
            ]),
            const SizedBox(height: 16),
            _buildDetailCard('معلومات المرسل', Icons.person_outline, [
              _DetailRow('الاسم / الجهة:', _currentMessage.sender),
              _DetailRow('رقم الهاتف:', _currentMessage.senderPhone.isNotEmpty ? _currentMessage.senderPhone : 'غير مسجل'),
            ]),
            const SizedBox(height: 16),
            _buildDetailCard('معلومات المستلم', Icons.person_pin_circle_outlined, [
              _DetailRow('الاسم / الجهة:', _currentMessage.receiver),
              _DetailRow('رقم الهاتف:', _currentMessage.receiverPhone.isNotEmpty ? _currentMessage.receiverPhone : 'غير مسجل'),
              _DetailRow('موقع المستلم / العنوان:', _currentMessage.receiverAddress.isNotEmpty ? _currentMessage.receiverAddress : 'غير مسجل'),
            ]),
             if (_currentMessage.notes.isNotEmpty) ...[
               const SizedBox(height: 16),
               _buildDetailCard('ملاحظات المرفقات', Icons.note_alt_outlined, [
                  _DetailRow('', _currentMessage.notes),
               ]),
             ],
             const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _currentMessage.status != 'تم التسليم' ? AppColors.primary : Colors.grey,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _currentMessage.status != 'تم التسليم' ? _markAsDelivered : null,
            child: const Text('تحديث الحالة إلى "تم التسليم"', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, IconData icon, List<_DetailRow> rows) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24),
            ...rows.map((r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: r.label.isEmpty ? Text(r.value, style: const TextStyle(fontSize: 16)) : 
                    Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.label, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                      const SizedBox(width: 16),
                      Expanded(child: Text(r.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.end)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'تم التسليم': return AppColors.success;
      case 'قيد المعالجة': return AppColors.warning;
      case 'تجاوز المدة': return AppColors.error;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'تم التسليم': return Icons.check_circle;
      case 'قيد المعالجة': return Icons.local_shipping;
      case 'تجاوز المدة': return Icons.error;
      default: return Icons.info;
    }
  }
}

class _DetailRow {
  final String label;
  final String value;
  _DetailRow(this.label, this.value);
}
