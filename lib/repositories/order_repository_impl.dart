import 'package:dartz/dartz.dart';
import '../core/failure.dart';
import '../data/order_local_data_source.dart';
import '../models/order_hive.dart';
import 'order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderLocalDataSource local;

  OrderRepositoryImpl(this.local);

  @override
  Future<Either<Failure, int>> insertOrder(Order order) async {
    try {
      final key = await local.insertOrder(order);
      return Right(key);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Order>> updateOrder(Order order) async {
    try {
      final updated = await local.updateOrder(order);
      return Right(updated);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteOrder(int key) async {
    try {
      await local.deleteOrder(key);
      return Right(unit);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getAllOrders() async {
    try {
      final list = await local.getAllOrders();
      return Right(list);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> searchOrders(String query) async {
    try {
      final list = await local.searchOrders(query);
      return Right(list);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> filterBy({String? status, bool? unpaid, bool dueToday = false}) async {
    try {
      final list = await local.filterBy(status: status, unpaid: unpaid, dueToday: dueToday);
      return Right(list);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getSummary() async {
    try {
      final map = await local.getSummary();
      return Right(map);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
