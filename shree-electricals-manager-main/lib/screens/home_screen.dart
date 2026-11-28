import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/customer.dart';
import 'detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Customer>('customers');
    return Scaffold(
      appBar: AppBar(title: const Text("Estimations"), backgroundColor: Colors.indigo, foregroundColor: Colors.white),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<Customer> box, _) {
          if (box.isEmpty) return const Center(child: Text("No estimations yet. Tap + to create one!"));
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, i) {
              final c = box.getAt(i)!;
              return Card(child: ListTile(
                leading: const Icon(Icons.folder, color: Colors.indigo),
                title: Text(c.name),
                subtitle: Text(c.phone),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(customer: c))),
              ));
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDialog(context) {
    final controller = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text("New Estimation"),
      content: TextField(controller: controller, decoration: const InputDecoration(labelText: "Customer Name")),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(onPressed: () {
          Hive.box<Customer>('customers').add(Customer(id: const Uuid().v4(), name: controller.text, phone: "", address: "", items: []));
          Navigator.pop(context);
        }, child: const Text("Create")),
      ],
    ));
  }
}