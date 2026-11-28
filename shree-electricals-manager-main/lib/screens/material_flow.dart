import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/project_model.dart';
import '../models/area_model.dart';
import '../models/material_item.dart';
import '../services/pdf_service.dart';

// --- HELPER: Universal Delete Confirmation Dialog ---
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

class MaterialProjectScreen extends StatefulWidget {
  final Project project;
  const MaterialProjectScreen({super.key, required this.project});
  @override
  State<MaterialProjectScreen> createState() => _MaterialProjectScreenState();
}

class _MaterialProjectScreenState extends State<MaterialProjectScreen> {
  final _areaController = TextEditingController();

  void _addArea() {
    if (_areaController.text.isNotEmpty) {
      final areasBox = Hive.box<Area>('areas');
      final newArea = Area(areaName: _areaController.text.trim());
      areasBox.add(newArea);
      setState(() {
        widget.project.materialAreas ??= HiveList(areasBox);
        widget.project.materialAreas!.add(newArea);
        widget.project.save();
      });
      _areaController.clear();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Material List"), backgroundColor: Colors.teal, foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.picture_as_pdf), onPressed: () => PdfService.generateMaterialList(widget.project))
        ],
      ),
      body: ListView.builder(
        itemCount: widget.project.materialAreas?.length ?? 0,
        itemBuilder: (context, i) {
          final area = widget.project.materialAreas![i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text(area.areaName, style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _confirmDelete(context, "Delete Area?", "Are you sure you want to delete ${area.areaName}?", () {
                      setState(() {
                        widget.project.materialAreas!.removeAt(i);
                        widget.project.save();
                        Hive.box<Area>('areas').delete(area.key);
                      });
                    }),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 18),
                ],
              ),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AreaMaterialScreen(area: area))).then((_) => setState((){})),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
            title: const Text("New Area (Material)"),
            content: TextField(controller: _areaController, autofocus: true),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(onPressed: _addArea, child: const Text("Add"))
            ]
        )),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class AreaMaterialScreen extends StatefulWidget {
  final Area area;
  const AreaMaterialScreen({super.key, required this.area});
  @override
  State<AreaMaterialScreen> createState() => _AreaMaterialScreenState();
}

class _AreaMaterialScreenState extends State<AreaMaterialScreen> {
  void _openCatalog() {
    final catalog = Hive.box<MaterialItem>('material_catalog');
    final _newCtrl = TextEditingController();
    List<MaterialItem> temp = [];

    showModalBottomSheet(context: context, isScrollControlled: true, builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                Expanded(child: TextField(controller: _newCtrl, decoration: const InputDecoration(hintText: "New Material"))),
                IconButton(icon: const Icon(Icons.add_circle, color: Colors.teal), onPressed: () {
                  if (_newCtrl.text.isNotEmpty) {
                    catalog.add(MaterialItem(name: _newCtrl.text.trim()));
                    _newCtrl.clear(); setModalState((){});
                  }
                })
              ]),
              const Divider(),
              SizedBox(height: 300, child: ValueListenableBuilder(
                  valueListenable: catalog.listenable(),
                  builder: (context, Box<MaterialItem> box, _) => ListView.builder(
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
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(45)),
                  onPressed: () {
                    setState(() {
                      widget.area.materials ??= [];
                      for (var t in temp) {
                        if (!widget.area.materials!.any((e) => e.name == t.name)) {
                          widget.area.materials!.add(MaterialItem(name: t.name, quantity: 1));
                        }
                      }
                      widget.area.save();
                    });
                    Navigator.pop(context);
                  }, child: const Text("Insert Materials"))
            ])
        )
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${widget.area.areaName} Materials"), backgroundColor: Colors.teal, foregroundColor: Colors.white),
      body: Column(children: [
        ListTile(title: const Text("Select Materials", style: TextStyle(fontWeight: FontWeight.bold)), trailing: const Icon(Icons.add_shopping_cart, color: Colors.teal), tileColor: Colors.teal.withOpacity(0.05), onTap: _openCatalog),
        Expanded(child: ListView.builder(
            itemCount: widget.area.materials?.length ?? 0,
            itemBuilder: (context, i) {
              final item = widget.area.materials![i];
              return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Row(
                      children: [
                        const Text("Qty: "),
                        SizedBox(width: 80, child: TextFormField(
                          key: Key("mat_${item.name}"),
                          decoration: const InputDecoration(isDense: true), keyboardType: TextInputType.number,
                          initialValue: item.quantity > 0 ? item.quantity.toString() : "",
                          onChanged: (v) { item.quantity = double.tryParse(v) ?? 1; item.save(); },
                        )),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        _confirmDelete(context, "Delete Item", "Remove this material from ${widget.area.areaName}?", () {
                          setState((){ widget.area.materials!.removeAt(i); widget.area.save(); });
                        });
                      },
                    ),
                  ));
            }
        ))
      ]),
    );
  }
}