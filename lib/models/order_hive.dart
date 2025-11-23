import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import 'orders_list.dart';
import 'add_edit_order.dart';
import 'package:intl/intl.dart';
import 'package:hive/hive.dart';

part 'order_hive.g.dart';

@HiveType(typeId: 0)
class Order extends HiveObject {
  @HiveField(0)
  String customerName;

  @HiveField(1)
  String serviceType;

  @HiveField(2)
  double price;

  @HiveField(3)
  String status; // "Ongoing" | "Ready"

  @HiveField(4)
  bool isPaid;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime? dueDate;

  Order({
    required this.customerName,
    required this.serviceType,
    required this.price,
    this.status = 'Ongoing',
    this.isPaid = false,
    DateTime? createdAt,
    this.dueDate,
  }) : createdAt = createdAt ?? DateTime.now();

  // Manual equality
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Order &&
          runtimeType == other.runtimeType &&
          customerName == other.customerName &&
          serviceType == other.serviceType &&
          price == other.price &&
          status == other.status &&
          isPaid == other.isPaid &&
          createdAt == other.createdAt &&
          dueDate == other.dueDate;

  @override
  int get hashCode =>
      customerName.hashCode ^
      serviceType.hashCode ^
      price.hashCode ^
      status.hashCode ^
      isPaid.hashCode ^
      createdAt.hashCode ^
      (dueDate?.hashCode ?? 0);
}

// Manual TypeAdapter (keeps you independent from code generation)
class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 0;

  @override
  Order read(BinaryReader reader) {
    final customerName = reader.readString();
    final serviceType = reader.readString();
    final price = reader.readDouble();
    final status = reader.readString();
    final isPaid = reader.readBool();
    final createdAtMillis = reader.readInt();
    final hasDue = reader.readBool();
    DateTime? due;
    if (hasDue) {
      due = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    }
    return Order(
      customerName: customerName,
      serviceType: serviceType,
      price: price,
      status: status,
      isPaid: isPaid,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      dueDate: due,
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    writer.writeString(obj.customerName);
    writer.writeString(obj.serviceType);
    writer.writeDouble(obj.price);
    writer.writeString(obj.status);
    writer.writeBool(obj.isPaid);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    if (obj.dueDate != null) {
      writer.writeBool(true);
      writer.writeInt(obj.dueDate!.millisecondsSinceEpoch);
    } else {
      writer.writeBool(false);
    }
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic> summary = {'ongoing': 0, 'ready': 0, 'paid': 0, 'dailyIncome': 0.0};
  final db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future _loadSummary() async {
    final s = await db.getSummary();
    setState(() => summary = s);
  }

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.simpleCurrency();
    return Scaffold(
      appBar: AppBar(title: const Text('LaundryLog - Dashboard')),
      body: RefreshIndicator(
        onRefresh: _loadSummary,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                title: const Text('Ongoing'),
                trailing: Text('${summary['ongoing']}'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Ready'),
                trailing: Text('${summary['ready']}'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Paid Orders'),
                trailing: Text('${summary['paid']}'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Today Income'),
                trailing: Text(cur.format(summary['dailyIncome'] ?? 0)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add New Order'),
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditOrderScreen()));
                _loadSummary();
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              child: const Text('View All Orders'),
              onPressed: () => Navigator.pushNamed(context, '/orders'),
            )
          ],
        ),
      ),
    );
  }
}