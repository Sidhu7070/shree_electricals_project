import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/customer.dart';
import '../services/pdf_helper.dart';

class DetailScreen extends StatefulWidget {
  final Customer customer;
  const DetailScreen({super.key, required this.customer});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _area = TextEditingController();
  final _qty = TextEditingController();
  final _price = TextEditingController();

  double get total => widget.customer.items.fold(0, (sum, i) => sum + i.total);

  void _add() {
    setState(() {
      widget.customer.items.add(WorkItem(description: _area.text, quantity: double.parse(_qty.text), price: double.parse(_price.text)));
      widget.customer.save();
    });
    _area.clear(); _qty.clear(); _price.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.customer.name)),
      body: Column(children: [
        Expanded(child: ListView.builder(
          itemCount: widget.customer.items.length,
          itemBuilder: (_, i) => ListTile(title: Text(widget.customer.items[i].description), trailing: Text("₹${widget.customer.items[i].total}")),
        )),
        Padding(padding: const EdgeInsets.all(8.0), child: Column(children: [
          TextField(controller: _area, decoration: const InputDecoration(labelText: "Item")),
          Row(children: [
            Expanded(child: TextField(controller: _qty, decoration: const InputDecoration(labelText: "Qty"), keyboardType: TextInputType.number)),
            Expanded(child: TextField(controller: _price, decoration: const InputDecoration(labelText: "Price"), keyboardType: TextInputType.number)),
            IconButton(onPressed: _add, icon: const Icon(Icons.add_circle)),
          ]),
          Text("Total: ₹$total", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ElevatedButton(onPressed: () => PdfHelper.generate(widget.customer, total), child: const Text("Generate PDF")),
        ])),
      ]),
    );
  }
}