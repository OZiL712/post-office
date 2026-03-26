import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message.dart';
import '../models/office.dart';

class DbService {
  static const String _officesKey = 'offices_data';
  static const String _messagesKey = 'messages_data';
  
  static final DbService _instance = DbService._internal();
  factory DbService() => _instance;
  DbService._internal();

  SharedPreferences? _prefs;
  Office? currentOffice;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // إدخال بيانات مبدئية حقيقية إذا كانت قاعدة البيانات فارغة لتجربة التطبيق
    final msgs = await getMessages();
    if (msgs.isEmpty) {
      await addMessage(MailMessage(id: 'MSG-001', sender: 'وزارة الاتصالات', receiver: 'جامعة صنعاء', status: 'تم التسليم', category: 'رسمية', date: DateTime.now().subtract(const Duration(hours: 2)), senderPhone: '', receiverPhone: '', receiverAddress: '', expectedDate: DateTime.now().add(const Duration(days: 1)), notes: ''));
      await addMessage(MailMessage(id: 'MSG-002', sender: 'أحمد صالح', receiver: 'شركة يمن موبايل', status: 'قيد المعالجة', category: 'طرد', date: DateTime.now(), senderPhone: '', receiverPhone: '', receiverAddress: '', expectedDate: DateTime.now().add(const Duration(days: 2)), notes: ''));
      await addMessage(MailMessage(id: 'MSG-003', sender: 'محكمة الاستئناف', receiver: 'البنك المركزي', status: 'تجاوز المدة', category: 'مستعجلة', date: DateTime.now().subtract(const Duration(days: 3)), senderPhone: '', receiverPhone: '', receiverAddress: '', expectedDate: DateTime.now().subtract(const Duration(days: 1)), notes: ''));
    }
  }

  // Auth Methods
  Future<bool> login(String name, String password) async {
    final offices = _getOffices();
    try {
      final match = offices.firstWhere((o) => o.name == name && o.password == password);
      currentOffice = match;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> registerOffice(Office office) async {
    final offices = _getOffices();
    // التحقق من أن المكتب غير مسجل مسبقاً
    if (offices.any((o) => o.name == office.name)) return false;
    offices.add(office);
    await _prefs!.setString(_officesKey, jsonEncode(offices.map((o) => o.toJson()).toList()));
    currentOffice = office;
    return true;
  }

  List<Office> _getOffices() {
    final str = _prefs!.getString(_officesKey);
    if (str == null) return [];
    Iterable l = jsonDecode(str);
    return List<Office>.from(l.map((model) => Office.fromJson(model)));
  }

  // Messages Methods
  Future<List<MailMessage>> getMessages() async {
    final str = _prefs!.getString(_messagesKey);
    if (str == null) return [];
    Iterable l = jsonDecode(str);
    var list = List<MailMessage>.from(l.map((model) => MailMessage.fromJson(model)));
    list.sort((a,b) => b.date.compareTo(a.date)); // عرض الأحدث أولاً
    return list;
  }

  Future<void> addMessage(MailMessage msg) async {
    final msgs = await getMessages();
    msgs.insert(0, msg);
    await _prefs!.setString(_messagesKey, jsonEncode(msgs.map((m) => m.toJson()).toList()));
  }

  Future<void> deleteMessage(String id) async {
    final msgs = await getMessages();
    msgs.removeWhere((m) => m.id == id);
    await _prefs!.setString(_messagesKey, jsonEncode(msgs.map((m) => m.toJson()).toList()));
  }

  Future<void> updateMessageStatus(String id, String status) async {
    final msgs = await getMessages();
    final idx = msgs.indexWhere((m) => m.id == id);
    if (idx != -1) {
      final old = msgs[idx];
      msgs[idx] = MailMessage(
        id: old.id, sender: old.sender, senderPhone: old.senderPhone,
        receiver: old.receiver, receiverPhone: old.receiverPhone, receiverAddress: old.receiverAddress, 
        status: status, category: old.category, date: old.date, expectedDate: old.expectedDate, notes: old.notes,
      );
      await _prefs!.setString(_messagesKey, jsonEncode(msgs.map((m) => m.toJson()).toList()));
    }
  }
}
