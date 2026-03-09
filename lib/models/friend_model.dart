class FriendModel {
  final String id;
  final String name;
  final String phone;
  final double totalGiven;
  final double totalReturned;
  final double balance;
  final DateTime createdAt;
  final DateTime? expectedReturnDate;

  FriendModel({
    required this.id,
    required this.name,
    this.phone = '',
    this.totalGiven = 0.0,
    this.totalReturned = 0.0,
    this.balance = 0.0,
    required this.createdAt,
    this.expectedReturnDate,
  });

  factory FriendModel.fromMap(Map<String, dynamic> data, String documentId) {
    return FriendModel(
      id: documentId,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      totalGiven: (data['totalGiven'] ?? 0.0).toDouble(),
      totalReturned: (data['totalReturned'] ?? 0.0).toDouble(),
      balance: (data['balance'] ?? 0.0).toDouble(),
      createdAt: data['createdAt'] != null 
          ? DateTime.parse(data['createdAt']) 
          : DateTime.now(),
      expectedReturnDate: data['expectedReturnDate'] != null 
          ? DateTime.parse(data['expectedReturnDate']) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'totalGiven': totalGiven,
      'totalReturned': totalReturned,
      'balance': balance,
      'createdAt': createdAt.toIso8601String(),
      'expectedReturnDate': expectedReturnDate?.toIso8601String(),
    };
  }
}
