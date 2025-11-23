class Order {
  int? id;
  String customerName;
  String serviceType;
  double price;
  String status; // e.g., "Ongoing","Ready"
  bool isPaid;
  DateTime createdAt;
  DateTime? dueDate;

  Order({
    this.id,
    required this.customerName,
    required this.serviceType,
    required this.price,
    this.status = 'Ongoing',
    this.isPaid = false,
    DateTime? createdAt,
    this.dueDate,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Order.fromMap(Map<String, dynamic> m) => Order(
        id: m['id'] as int?,
        customerName: m['customerName'] as String,
        serviceType: m['serviceType'] as String,
        price: (m['price'] as num).toDouble(),
        status: m['status'] as String,
        isPaid: (m['isPaid'] as int) == 1,
        createdAt: DateTime.parse(m['createdAt'] as String),
        dueDate: m['dueDate'] != null ? DateTime.parse(m['dueDate'] as String) : null,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'customerName': customerName,
        'serviceType': serviceType,
        'price': price,
        'status': status,
        'isPaid': isPaid ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
      };
}
