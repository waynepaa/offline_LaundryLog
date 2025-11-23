import 'package:hive_flutter/hive_flutter.dart';
import '../models/order_hive.dart';

Future<void> registerHiveAdaptersAndOpenBoxes() async {
  await Hive.initFlutter();
  // Register adapters (id must match OrderAdapter.typeId)
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(OrderAdapter());
  }
  // Open boxes
  if (!Hive.isBoxOpen('orders')) {
    await Hive.openBox<Order>('orders');
  }
}
