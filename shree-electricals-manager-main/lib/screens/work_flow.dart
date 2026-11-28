import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/project_model.dart';
import '../models/area_model.dart';
import '../models/work_item.dart';
import '../services/pdf_service.dart';

void _confirmDelete(BuildContext context, String title, String content, VoidCallback onConfirm) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Text(content),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            Navigator.pop(ctx);
            onConfirm();
          },
          child: const Text("Delete", style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

class WorkProjectScreen extends StatefulWidget {
  final Project project;
  const WorkProjectScreen({super.key, required this.project});
  @override
  State<WorkProjectScreen> createState() => _WorkProjectScreenState();
}

class _WorkProjectScreenState extends State<WorkProjectScreen> {
  final _areaController = TextEditingController();
  Offset? _fabPosition;

  double get _grandTotal {
    double total = 0;
    widget.project.workAreas?.forEach((a) {
      if (a.works != null) {
        for (var w in a.works!) { total += w.total; }
      }
    });
    return total;
  }

  double get _totalAdvance {
    double total = 0;
    if (widget.project.workAreas != null) {
      for (var area in widget.project.workAreas!) {
        total += (area.advanceAmount ?? 0.0);
      }
    }
    return total;
  }

  void _addArea() {
    if (_areaController.text.isNotEmpty) {
      final areasBox = Hive.box<Area>('areas');
      final newArea = Area(areaName: _areaController.text.trim(), workDate: DateTime.now());
      areasBox.add(newArea);
      setState(() {
        widget.project.workAreas ??= HiveList(areasBox);
        widget.project.workAreas!.add(newArea);
        widget.project.save();
      });
      _areaController.clear();
      Navigator.pop(context);
    }
  }

  void _sendProjectCompletionSms() async {
    final total = _grandTotal;
    final advance = _totalAdvance;
    final balance = total - advance;

    final msg = "Shree Electricals: Hi ${widget.project.customerName}, your electrical work is completed.\n"
        "Total Bill: Rs. ${total.toStringAsFixed(2)}\n"
        "Total Advance Received: Rs. ${advance.toStringAsFixed(2)}\n"
        "Balance Due: Rs. ${balance.toStringAsFixed(2)}\n"
        "Thank you!";

    final uri = Uri.parse("sms:${widget.project.phoneNumber}?body=${Uri.encodeComponent(msg)}");
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Work Bill"), backgroundColor: Colors.indigo, foregroundColor: Colors.white,
        actions: [
          IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () {
                widget.project.advanceAmount = _totalAdvance;
                widget.project.save();
                PdfService.generateWorkBill(widget.project, _grandTotal);
              }
          )
        ],
      ),
      body: LayoutBuilder(
          builder: (context, constraints) {
            if (_fabPosition == null) {
              _fabPosition = Offset(constraints.maxWidth - 75, constraints.maxHeight - 85);
            }
            return Stack(
              children: [
                Column(children: [
                  Container(
                    padding: const EdgeInsets.all(15), color: Colors.indigo.shade50,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.project.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text("${widget.project.location} | ${widget.project.phoneNumber}"),
                    ]),
                  ),
                  Expanded(child: ListView.builder(
                    itemCount: widget.project.workAreas?.length ?? 0,
                    itemBuilder: (context, i) {
                      final area = widget.project.workAreas![i];
                      return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          child: ListTile(
                            title: Text(area.areaName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: area.workDate != null
                                ? Text("Date: ${area.workDate!.day}/${area.workDate!.month}/${area.workDate!.year}", style: const TextStyle(color: Colors.grey, fontSize: 12))
                                : null,
                            trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AreaWorkScreen(area: area, project: widget.project))).then((_) => setState((){})),
                          )
                      );
                    },
                  )),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]
                    ),
                    child: Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text("Grand Total:", style: TextStyle(fontSize: 16)),
                        Text("₹${_grandTotal.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo))
                      ]),
                      const SizedBox(height: 12),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text("Total Advance (Auto-Sum):", style: TextStyle(fontSize: 15)),
                        Text("- ₹${_totalAdvance.toStringAsFixed(2)}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16))
                      ]),
                      const SizedBox(height: 12),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text("Balance Due:", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("₹${(_grandTotal - _totalAdvance).toStringAsFixed(2)}", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16))
                      ]),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.send_to_mobile),
                          label: const Text("Send Completion SMS"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                          onPressed: _sendProjectCompletionSms,
                        ),
                      )
                    ]),
                  )
                ]),
                Positioned(
                  left: _fabPosition!.dx,
                  top: _fabPosition!.dy,
                  child: GestureDetector(
                    onPanUpdate: (details) {
                      setState(() {
                        _fabPosition = Offset(
                          (_fabPosition!.dx + details.delta.dx).clamp(0.0, constraints.maxWidth - 56.0),
                          (_fabPosition!.dy + details.delta.dy).clamp(0.0, constraints.maxHeight - 56.0),
                        );
                      });
                    },
                    child: FloatingActionButton(
                      onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
                          title: const Text("New Area (Work)"),
                          content: TextField(controller: _areaController, autofocus: true),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                            ElevatedButton(onPressed: _addArea, child: const Text("Add"))
                          ]
                      )),
                      backgroundColor: Colors.indigo,
                      elevation: 8,
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                ),
              ],
            );
          }
      ),
    );
  }
}

class AreaWorkScreen extends StatefulWidget {
  final Area area;
  final Project project;
  const AreaWorkScreen({super.key, required this.area, required this.project});
  @override
  State<AreaWorkScreen> createState() => _AreaWorkScreenState();
}

class _AreaWorkScreenState extends State<AreaWorkScreen> {

  double get _areaTotal {
    double sum = 0.0;
    if (widget.area.works != null) {
      for (var item in widget.area.works!) { sum += item.total; }
    }
    return sum;
  }

  // NEW: Function to pick the Area Work Date
  Future<void> _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: widget.area.workDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        widget.area.workDate = pickedDate;
        widget.area.save();
      });
    }
  }

  void _sendAreaSms() async {
    final advance = widget.area.advanceAmount ?? 0.0;
    final dateStr = widget.area.workDate != null ? " on ${widget.area.workDate!.day}/${widget.area.workDate!.month}/${widget.area.workDate!.year}" : "";
    final msg = "Shree Electricals: Hi ${widget.project.customerName}, an advance of Rs. ${advance.toStringAsFixed(2)} has been received specifically for the ${widget.area.areaName} work$dateStr. Thank you!";
    final uri = Uri.parse("sms:${widget.project.phoneNumber}?body=${Uri.encodeComponent(msg)}");
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  void _openCatalog() {
    final catalog = Hive.box<WorkItem>('work_catalog');
    final _newCtrl = TextEditingController();
    List<WorkItem> temp = [];

    showModalBottomSheet(context: context, isScrollControlled: true, builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Expanded(child: TextField(controller: _newCtrl, decoration: const InputDecoration(hintText: "New Work Task"))),
                IconButton(icon: const Icon(Icons.add_circle, color: Colors.indigo), onPressed: () {
                  if (_newCtrl.text.isNotEmpty) {
                    catalog.add(WorkItem(name: _newCtrl.text.trim()));
                    _newCtrl.clear(); setModalState((){});
                  }
                })
              ]),
              const Divider(),
              SizedBox(height: 300, child: ValueListenableBuilder(
                  valueListenable: catalog.listenable(),
                  builder: (context, Box<WorkItem> box, _) => ListView.builder(
                      itemCount: box.length,
                      itemBuilder: (context, i) {
                        final item = box.getAt(i)!;
                        final isChecked = temp.any((e) => e.name == item.name);
                        return ListTile(
                          title: Text(item.name),
                          trailing: Checkbox(value: isChecked, onChanged: (v) => setModalState(() { v! ? temp.add(item) : temp.removeWhere((e)=>e.name==item.name); })),
                          onLongPress: () {
                            _confirmDelete(context, "Delete Catalog Item", "Remove '${item.name}' permanently from catalog?", () {
                              box.deleteAt(i);
                              setModalState((){});
                            });
                          },
                        );
                      }
                  )
              )),
              ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(45)),
                  onPressed: () {
                    setState(() {
                      widget.area.works ??= [];
                      for (var t in temp) {
                        if (!widget.area.works!.any((e) => e.name == t.name)) {
                          widget.area.works!.add(WorkItem(name: t.name, quantity: 1, price: 0));
                        }
                      }
                      widget.area.save();
                    });
                    Navigator.pop(context);
                  }, child: const Text("Insert Work"))
            ])
        )
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.area.areaName} Work"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              _confirmDelete(context, "Delete Area?", "Are you sure you want to delete ${widget.area.areaName}?", () {
                widget.project.workAreas?.remove(widget.area);
                widget.project.save();
                Hive.box<Area>('areas').delete(widget.area.key);
                Navigator.pop(context);
              });
            },
          )
        ],
      ),
      body: Column(children: [
        // NEW: Date Picker UI added to the top of the area screen
        ListTile(
          tileColor: Colors.amber.shade50,
          leading: const Icon(Icons.calendar_month, color: Colors.indigo),
          title: const Text("Work Date for this Area"),
          subtitle: Text(
              widget.area.workDate != null
                  ? "${widget.area.workDate!.day.toString().padLeft(2, '0')}/${widget.area.workDate!.month.toString().padLeft(2, '0')}/${widget.area.workDate!.year}"
                  : "Tap to set date",
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)
          ),
          trailing: const Icon(Icons.edit, size: 20),
          onTap: _pickDate,
        ),
        ListTile(title: const Text("Select Work Tasks", style: TextStyle(fontWeight: FontWeight.bold)), trailing: const Icon(Icons.construction, color: Colors.indigo), tileColor: Colors.indigo.withOpacity(0.05), onTap: _openCatalog),
        Expanded(child: ListView.builder(
            itemCount: widget.area.works?.length ?? 0,
            itemBuilder: (context, i) {
              final item = widget.area.works![i];
              return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                _confirmDelete(context, "Delete Item", "Remove this work item from ${widget.area.areaName}?", () {
                                  setState((){ widget.area.works!.removeAt(i); widget.area.save(); });
                                });
                              }
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: TextFormField(
                          key: Key("qty_${item.name}"),
                          decoration: const InputDecoration(labelText: "Qty", border: OutlineInputBorder(), isDense: true), keyboardType: TextInputType.number,
                          initialValue: item.quantity > 0 ? item.quantity.toString() : "",
                          onChanged: (v) { setState((){ item.quantity = double.tryParse(v) ?? 1; item.save(); }); },
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: TextFormField(
                          key: Key("price_${item.name}"),
                          decoration: const InputDecoration(labelText: "Price", border: OutlineInputBorder(), isDense: true), keyboardType: TextInputType.number,
                          initialValue: item.price > 0 ? item.price.toString() : "",
                          onChanged: (v) { setState((){ item.price = double.tryParse(v) ?? 0; item.save(); }); },
                        )),
                        const SizedBox(width: 15),
                        SizedBox(
                          width: 80,
                          child: Text("₹${item.total.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo, fontSize: 16), textAlign: TextAlign.right),
                        )
                      ])
                    ]),
                  ));
            }
        )),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]),
          child: Column(
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("Area Subtotal:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text("₹${_areaTotal.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.indigo)),
              ]),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: "Advance Received (This Area Only)", border: OutlineInputBorder(), isDense: true, prefixText: "₹ "),
                keyboardType: TextInputType.number,
                initialValue: (widget.area.advanceAmount ?? 0.0) > 0 ? widget.area.advanceAmount.toString() : "",
                onChanged: (v) { widget.area.advanceAmount = double.tryParse(v) ?? 0.0; widget.area.save(); },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.sms),
                  label: const Text("Send Area Advance SMS"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                  onPressed: _sendAreaSms,
                ),
              )
            ],
          ),
        )
      ]),
    );
  }
}