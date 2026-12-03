import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Order MVP',
        theme: ThemeData(primarySwatch: Colors.indigo),
        home: const OrderScreen(),
      );
}

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});
  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  Future<List<Order>> _ordersFuture = Future.value(<Order>[]);
  final TextEditingController _itemCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

  void _refreshOrders() async {
    final orders = await _loadOrders();
    if (!mounted) return;
    setState(() {
      _ordersFuture = Future.value(orders);
    });
  }
/////////////////////////////need-your-personal-modification//////////////////////////////////
  Future<List<Order>> _loadOrders() async {
    final resp = await http.get(Uri.parse('http://192.168.0.203:8000/orders')); //use your computer's local IP 
    if (resp.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(resp.body);
      return jsonList.map((json) => Order.fromJson(json)).toList();
    }
    return [];
  }

  Future<void> _placeOrder() async {
    final body = jsonEncode({
      'item': _itemCtrl.text.trim(),
      'qty': int.tryParse(_qtyCtrl.text) ?? 1,
    });
    final resp = await http.post(
      Uri.parse('http://192.168.0.203:8000/orders'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      _refreshOrders();
      _itemCtrl.clear();
      _qtyCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed!')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to place order')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Place an Order')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _itemCtrl,
              decoration: const InputDecoration(labelText: 'Item name'),
            ),
            TextField(
              controller: _qtyCtrl,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _placeOrder,
              child: const Text('Place Order'),
            ),
            Expanded(child: OrderList(_ordersFuture)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widget that shows the list of orders received from the backend.
// It uses a FutureBuilder so the UI updates automatically when new orders arrive.
// ---------------------------------------------------------------------------
class OrderList extends StatelessWidget {
  const OrderList(this.ordersFuture, {super.key});
  final Future<List<Order>> ordersFuture;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Order>>(
    future: ordersFuture,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError || !snapshot.hasData) {
        return const Center(child: Text('No orders yet'));
      }
      final orders = snapshot.data!;
      return ListView.builder(
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final o = orders[index];
          return ListTile(
            title: Text('${o.item} (qty: ${o.qty})'),
            subtitle: Text('ID: ${o.id} • Status: ${o.status}'),
          );
        },
      );
    },
  );
}

// Simple model matching the DB row
class Order {
  final int id;
  final String item;
  final int qty;
  final String status;
  Order({required this.id, required this.item, required this.qty, required this.status});
  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'],
        item: json['item'],
        qty: json['qty'],
        status: json['status'],
      );
}