import 'package:flutter/material.dart';
import '../models/order.dart';
import '../db/database_helper.dart';
import 'package:intl/intl.dart';

class AddEditOrderScreen extends StatefulWidget {
  final Order? order;
  const AddEditOrderScreen({super.key, this.order});
  @override
  State<AddEditOrderScreen> createState() => _AddEditOrderScreenState();
}

class _AddEditOrderScreenState extends State<AddEditOrderScreen> {
  final _form = GlobalKey<FormState>();
  final db = DatabaseHelper.instance;
  late TextEditingController customerC;
  late TextEditingController serviceC;
  late TextEditingController priceC;
  String status = 'Ongoing';
  bool isPaid = false;
  DateTime? dueDate;

  @override
  void initState() {
    super.initState();
    final o = widget.order;
    customerC = TextEditingController(text: o?.customerName ?? '');
    serviceC = TextEditingController(text: o?.serviceType ?? '');
    priceC = TextEditingController(text: o != null ? o.price.toStringAsFixed(2) : '');
    status = o?.status ?? 'Ongoing';
    isPaid = o?.isPaid ?? false;
    dueDate = o?.dueDate;
  }

  @override
  void dispose() {
    customerC.dispose();
    serviceC.dispose();
    priceC.dispose();
    super.dispose();
  }

  Future _save() async {
    if (!_form.currentState!.validate()) return;
    final o = Order(
      id: widget.order?.id,
      customerName: customerC.text.trim(),
      serviceType: serviceC.text.trim(),
      price: double.tryParse(priceC.text) ?? 0,
      status: status,
      isPaid: isPaid,
      dueDate: dueDate,
      createdAt: widget.order?.createdAt,
    );
    if (o.id == null) {
      await db.insertOrder(o);
    } else {
      await db.updateOrder(o);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future _pickDueDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: dueDate ?? now, firstDate: now.subtract(const Duration(days: 365)), lastDate: now.add(const Duration(days: 365)));
    if (d != null) setState(() => dueDate = d);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat.yMd();
    return Scaffold(
      appBar: AppBar(title: Text(widget.order == null ? 'Add Order' : 'Edit Order')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _form,
          child: ListView(children: [
            TextFormField(controller: customerC, decoration: const InputDecoration(labelText: 'Customer name'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
            TextFormField(controller: serviceC, decoration: const InputDecoration(labelText: 'Service type'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
            TextFormField(controller: priceC, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.numberWithOptions(decimal: true)),
            DropdownButtonFormField<String>(
              value: status,
              items: const ['Ongoing', 'Ready'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => status = v ?? status),
              decoration: const InputDecoration(labelText: 'Status'),
            ),
            SwitchListTile(
              title: const Text('Paid'),
              value: isPaid,
              onChanged: (v) => setState(() => isPaid = v),
            ),
            ListTile(
              title: Text(dueDate == null ? 'No due date' : 'Due: ${df.format(dueDate!)}'),
              trailing: IconButton(icon: const Icon(Icons.calendar_today), onPressed: _pickDueDate),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: _save, child: const Text('Save'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
            ]),
          ]),
        ),
      ),
    );
  }
}
