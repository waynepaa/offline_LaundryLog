import 'package:dartz/dartz.dart';
import '../models/order_hive.dart';
import '../core/failure.dart';

abstract class OrderRepository {
  Future<Either<Failure, int>> insertOrder(Order order);
  Future<Either<Failure, Order>> updateOrder(Order order);
  Future<Either<Failure, Unit>> deleteOrder(int key);
  Future<Either<Failure, List<Order>>> getAllOrders();
  Future<Either<Failure, List<Order>>> searchOrders(String query);
  Future<Either<Failure, List<Order>>> filterBy({String? status, bool? unpaid, bool dueToday = false});
  Future<Either<Failure, Map<String, dynamic>>> getSummary();
}
