import '../models/order_hive.dart';

abstract class OrderLocalDataSource {
  Future<int> insertOrder(Order order);
  Future<Order> updateOrder(Order order);
  Future<void> deleteOrder(int key);
  Future<List<Order>> getAllOrders();
  Future<List<Order>> searchOrders(String query);
  Future<List<Order>> filterBy({String? status, bool? unpaid, bool dueToday = false});
  Future<Map<String, dynamic>> getSummary();
}
