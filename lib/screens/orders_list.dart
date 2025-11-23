import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/order.dart';
import 'add_edit_order.dart';
import 'package:intl/intl.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});
  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final db = DatabaseHelper.instance;
  List<Order> orders = [];
  String search = '';
  String filter = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    List<Order> res;
    if (search.isNotEmpty) {
      res = await db.searchOrders(search);
    } else if (filter == 'Unpaid') {
      res = await db.filterBy(unpaid: true);
    } else if (filter == 'Ready') {
      res = await db.filterBy(status: 'Ready');
    } else if (filter == 'Due Today') {
      res = await db.filterBy(dueToday: true);
    } else {
      res = await db.getAllOrders();
    }
    setState(() => orders = res);
  }

  Future _togglePaid(Order o) async {
    o.isPaid = !o.isPaid;
    await db.updateOrder(o);
    await _load();
  }

  Future _delete(Order o) async {
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete order?'),
        content: Text('Delete ${o.customerName} - ${o.serviceType}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await db.deleteOrder(o.id!);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cur = NumberFormat.simpleCurrency();
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by customer'),
                onChanged: (v) => setState(() {
                  search = v;
                  _load();
                }),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: filter,
              items: const ['All', 'Unpaid', 'Ready', 'Due Today'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) {
                if (v == null) return;
                filter = v;
                _load();
              },
            ),
          ]),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final o = orders[i];
                return ListTile(
                  title: Text(o.customerName),
                  subtitle: Text('${o.serviceType} • ${cur.format(o.price)} • ${o.status}'),
                  trailing: Wrap(spacing: 8, children: [
                    IconButton(
                      icon: Icon(o.isPaid ? Icons.check_box : Icons.check_box_outline_blank),
                      onPressed: () => _togglePaid(o),
                    ),
                    IconButton(icon: const Icon(Icons.edit), onPressed: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditOrderScreen(order: o)));
                      _load();
                    }),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(o)),
                  ]),
                  onTap: () {
                    // quick toggle status between Ongoing and Ready
                    o.status = o.status == 'Ready' ? 'Ongoing' : 'Ready';
                    db.updateOrder(o).then((_) => _load());
                  },
                );
              },
            ),
          ),
        )
      ]),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditOrderScreen()));
          _load();
        },
      ),
    );
  }
}
