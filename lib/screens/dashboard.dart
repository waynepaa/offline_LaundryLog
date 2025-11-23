import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../repositories/order_repository_impl.dart';
import '../data/order_local_data_source_impl.dart';
import '../core/failure.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic> summary = {'ongoing': 0, 'ready': 0, 'paid': 0, 'dailyIncome': 0.0};
  late final OrderRepositoryImpl repo;

  @override
  void initState() {
    super.initState();
    // simple instantiation; you can replace with DI later
    repo = OrderRepositoryImpl(OrderLocalDataSourceImpl());
    _loadSummary();
  }

  Future _loadSummary() async {
    final res = await repo.getSummary();
    res.fold((Failure f) {
      // on failure keep defaults or optionally show toast
    }, (Map<String, dynamic> s) {
      if (!mounted) return;
      setState(() => summary = s);
    });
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
                // keep your navigation to AddEditOrderScreen which should still work
                await Navigator.pushNamed(context, '/add');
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
