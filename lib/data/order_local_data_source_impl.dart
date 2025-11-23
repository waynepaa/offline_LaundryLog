import 'package:hive/hive.dart';
import '../models/order_hive.dart';
import 'order_local_data_source.dart';

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  static const boxName = 'orders';

  Box<Order> get _box => Hive.box<Order>(boxName);

  @override
  Future<int> insertOrder(Order order) async {
    final key = await _box.add(order);
    return key as int;
  }

  @override
  Future<Order> updateOrder(Order order) async {
    await order.save();
    return order;
  }

  @override
  Future<void> deleteOrder(int key) async {
    await _box.delete(key);
  }

  @override
  Future<List<Order>> getAllOrders() async {
    final values = _box.values.toList();
    values.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return values;
  }

  @override
  Future<List<Order>> searchOrders(String query) async {
    final q = query.toLowerCase();
    final res = _box.values.where((o) => o.customerName.toLowerCase().contains(q)).toList();
    res.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return res;
  }

  @override
  Future<List<Order>> filterBy({String? status, bool? unpaid, bool dueToday = false}) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final res = _box.values.where((o) {
      if (status != null && o.status != status) return false;
      if (unpaid == true && o.isPaid) return false;
      if (dueToday) {
        if (o.dueDate == null) return false;
        return !(o.dueDate!.isBefore(startOfDay) || o.dueDate!.isAfter(endOfDay));
      }
      return true;
    }).toList();
    res.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return res;
  }

  @override
  Future<Map<String, dynamic>> getSummary() async {
    final values = _box.values.toList();
    final ongoing = values.where((o) => o.status == 'Ongoing').length;
    final ready = values.where((o) => o.status == 'Ready').length;
    final paid = values.where((o) => o.isPaid).length;

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final dailyIncome = values.where((o) => o.isPaid && o.createdAt.isAfter(start) && o.createdAt.isBefore(end)).fold<double>(
        0.0, (prev, o) => prev + (o.price));
    return {'ongoing': ongoing, 'ready': ready, 'paid': paid, 'dailyIncome': dailyIncome};
  }
}
