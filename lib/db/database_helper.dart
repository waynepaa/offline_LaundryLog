import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/order.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;
  DatabaseHelper._init();

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB('laundry.db');
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerName TEXT,
        serviceType TEXT,
        price REAL,
        status TEXT,
        isPaid INTEGER,
        createdAt TEXT,
        dueDate TEXT
      )
    ''');
  }

  Future<int> insertOrder(Order o) async {
    final database = await db;
    return await database.insert('orders', o.toMap());
  }

  Future<int> updateOrder(Order o) async {
    final database = await db;
    return await database.update('orders', o.toMap(), where: 'id = ?', whereArgs: [o.id]);
  }

  Future<int> deleteOrder(int id) async {
    final database = await db;
    return await database.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Order>> getAllOrders() async {
    final database = await db;
    final maps = await database.query('orders', orderBy: 'createdAt DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  Future<List<Order>> searchOrders(String q) async {
    final database = await db;
    final maps = await database.query('orders',
        where: 'customerName LIKE ?', whereArgs: ['%$q%'], orderBy: 'createdAt DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  Future<List<Order>> filterBy({String? status, bool? unpaid, bool dueToday = false}) async {
    final database = await db;
    List<String> where = [];
    List<dynamic> args = [];
    if (status != null) {
      where.add('status = ?');
      args.add(status);
    }
    if (unpaid == true) {
      where.add('isPaid = 0');
    }
    if (dueToday) {
      final today = DateTime.now();
      final start = DateTime(today.year, today.month, today.day).toIso8601String();
      final end = DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();
      where.add('dueDate BETWEEN ? AND ?');
      args.addAll([start, end]);
    }
    final whereClause = where.isNotEmpty ? where.join(' AND ') : null;
    final maps = await database.query('orders', where: whereClause, whereArgs: args, orderBy: 'createdAt DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  Future<Map<String, dynamic>> getSummary() async {
    final database = await db;
    final ongoing = Sqflite.firstIntValue(await database.rawQuery("SELECT COUNT(*) FROM orders WHERE status = 'Ongoing'")) ?? 0;
    final ready = Sqflite.firstIntValue(await database.rawQuery("SELECT COUNT(*) FROM orders WHERE status = 'Ready'")) ?? 0;
    final paid = Sqflite.firstIntValue(await database.rawQuery("SELECT COUNT(*) FROM orders WHERE isPaid = 1")) ?? 0;
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day).toIso8601String();
    final end = DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();
    final incomeResult = await database.rawQuery(
      "SELECT SUM(price) as total FROM orders WHERE isPaid = 1 AND createdAt BETWEEN ? AND ?",
      [start, end],
    );
    final dailyIncome = (incomeResult.first['total'] ?? 0) as num;
    return {'ongoing': ongoing, 'ready': ready, 'paid': paid, 'dailyIncome': dailyIncome.toDouble()};
  }
}
