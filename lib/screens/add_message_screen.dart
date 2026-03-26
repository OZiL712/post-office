import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';
import '../services/db_service.dart';
import '../models/message.dart';

class AddMessageScreen extends StatefulWidget {
  const AddMessageScreen({super.key});

  @override
  State<AddMessageScreen> createState() => _AddMessageScreenState();
}

class _AddMessageScreenState extends State<AddMessageScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedCategory;
  final List<String> _categories = ['عادية', 'مستعجلة', 'رسمية', 'طرد'];
  
  final _senderController = TextEditingController();
  final _senderPhoneController = TextEditingController();
  final _receiverController = TextEditingController();
  final _receiverPhoneController = TextEditingController();
  final _receiverAddressController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة رسالة جديدة'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionHeader('بيانات الرسالة', Icons.mail_outline),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'تصنيف الرسالة'),
                        value: _selectedCategory,
                        items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                        onChanged: (val) => setState(() => _selectedCategory = val),
                        validator: (val) => val == null ? 'يرجى اختيار صنف' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'تاريخ الاستلام المتوقع',
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        controller: TextEditingController(text: '${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}'),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) setState(() => _selectedDate = date);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('بيانات المرسل', Icons.person_outline),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _senderController,
                        decoration: const InputDecoration(labelText: 'اسم المرسل / الجهة', prefixIcon: Icon(Icons.person)),
                        validator: (val) => val!.isEmpty ? 'يرجى إدخال اسم المرسل' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _senderPhoneController,
                        decoration: const InputDecoration(labelText: 'رقم هاتف المرسل', prefixIcon: Icon(Icons.phone)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('بيانات المستلم', Icons.person_pin_circle_outlined),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _receiverController,
                        decoration: const InputDecoration(labelText: 'اسم المستلم', prefixIcon: Icon(Icons.person)),
                        validator: (val) => val!.isEmpty ? 'يرجى إدخال اسم المستلم' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _receiverPhoneController,
                        decoration: const InputDecoration(labelText: 'رقم هاتف المستلم', prefixIcon: Icon(Icons.phone)),
                        validator: (val) => val!.isEmpty ? 'حقل مطلوب' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _receiverAddressController,
                        decoration: const InputDecoration(labelText: 'عنوان المستلم / المنطقة', prefixIcon: Icon(Icons.location_on)),
                        validator: (val) => val!.isEmpty ? 'حقل مطلوب' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isLoading ? null : () async {
                  if (_formKey.currentState!.validate()) {
                    setState(() => _isLoading = true);
                    final message = MailMessage(
                      id: "MSG-${const Uuid().v4().substring(0,6).toUpperCase()}",
                      sender: _senderController.text.trim(),
                      senderPhone: _senderPhoneController.text.trim(),
                      receiver: _receiverController.text.trim(),
                      receiverPhone: _receiverPhoneController.text.trim(),
                      receiverAddress: _receiverAddressController.text.trim(),
                      status: 'قيد المعالجة',
                      category: _selectedCategory!,
                      date: DateTime.now(),
                      expectedDate: _selectedDate,
                      notes: _notesController.text.trim(),
                    );
                    await DbService().addMessage(message);
                    setState(() => _isLoading = false);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تقييد الرسالة بنجاح!')));
                      Navigator.pop(context);
                    }
                  }
                },
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('حفظ وتسجيل الرسالة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
