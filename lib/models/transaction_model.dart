enum TransactionType { given, returned }

class TransactionModel {
  final String id;
  final String friendId;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String note;
  final DateTime? dueDate;

  TransactionModel({
    required this.id,
    required this.friendId,
    required this.amount,
    required this.type,
    required this.date,
    this.note = '',
    this.dueDate,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> data, String documentId) {
    return TransactionModel(
      id: documentId,
      friendId: data['friendId'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      type: data['type'] == 'returned' ? TransactionType.returned : TransactionType.given,
      date: data['date'] != null 
          ? DateTime.parse(data['date']) 
          : DateTime.now(),
      note: data['note'] ?? '',
      dueDate: data['dueDate'] != null 
          ? DateTime.parse(data['dueDate']) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'friendId': friendId,
      'amount': amount,
      'type': type == TransactionType.returned ? 'returned' : 'given',
      'date': date.toIso8601String(),
      'note': note,
      if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
    };
  }

  TransactionModel copyWith({
    String? id,
    String? friendId,
    double? amount,
    TransactionType? type,
    DateTime? date,
    String? note,
    DateTime? dueDate,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      friendId: friendId ?? this.friendId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
