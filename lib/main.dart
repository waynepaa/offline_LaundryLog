import 'package:flutter/material.dart';
import 'core/hive_registry.dart';
import 'screens/dashboard.dart';
import 'data/order_local_data_source_impl.dart';
import 'repositories/order_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await registerHiveAdaptersAndOpenBoxes();
  // You can create top-level singletons or use a DI container as needed.
  runApp(const LaundryApp());
}

class LaundryApp extends StatelessWidget {
  const LaundryApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaundryLog',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const DashboardScreen(),
      routes: {
        '/orders': (_) => const OrdersListScreen(),
        '/add': (_) => const AddEditOrderScreen(),
      },
    );
  }
}
