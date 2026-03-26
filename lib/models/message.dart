class MailMessage {
  final String id;
  final String sender;
  final String senderPhone;
  final String receiver;
  final String receiverPhone;
  final String receiverAddress;
  final String status;
  final String category;
  final DateTime date;
  final DateTime expectedDate;
  final String notes;

  MailMessage({
    required this.id,
    required this.sender,
    required this.senderPhone,
    required this.receiver,
    required this.receiverPhone,
    required this.receiverAddress,
    required this.status,
    required this.category,
    required this.date,
    required this.expectedDate,
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'sender': sender,
    'senderPhone': senderPhone,
    'receiver': receiver,
    'receiverPhone': receiverPhone,
    'receiverAddress': receiverAddress,
    'status': status,
    'category': category,
    'date': date.toIso8601String(),
    'expectedDate': expectedDate.toIso8601String(),
    'notes': notes,
  };

  factory MailMessage.fromJson(Map<String, dynamic> json) => MailMessage(
    id: json['id'],
    sender: json['sender'],
    senderPhone: json['senderPhone'] ?? '',
    receiver: json['receiver'],
    receiverPhone: json['receiverPhone'] ?? '',
    receiverAddress: json['receiverAddress'] ?? '',
    status: json['status'],
    category: json['category'],
    date: DateTime.parse(json['date']),
    expectedDate: json['expectedDate'] != null ? DateTime.parse(json['expectedDate']) : DateTime.parse(json['date']),
    notes: json['notes'] ?? '',
  );
}
