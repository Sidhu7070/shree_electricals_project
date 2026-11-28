import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/project_model.dart';
import '../models/area_model.dart';
import '../models/material_item.dart';
import '../models/work_item.dart';

class BackupService {
  /// Exports all client projects, material catalogs, and work catalogs into a shareable backup file
  static Future<void> exportBackup(BuildContext context) async {
    try {
      final projectsBox = Hive.box<Project>('projects');
      final materialCatalogBox = Hive.box<MaterialItem>('material_catalog');
      final workCatalogBox = Hive.box<WorkItem>('work_catalog');

      // 1. Structure the new split-database information into clean JSON format
      final Map<String, dynamic> backupData = {
        'projects': projectsBox.values.map((p) => {
          'name': p.customerName,
          'phone': p.phoneNumber,
          'location': p.location,
          'advanceAmount': p.advanceAmount,
          'createdAt': p.createdAt.toIso8601String(),
          'materialAreas': p.materialAreas?.map((a) => {
            'areaName': a.areaName,
            'advanceAmount': a.advanceAmount,
            'materials': a.materials?.map((m) => {
              'name': m.name,
              'quantity': m.quantity,
              'isSelected': m.isSelected,
            }).toList(),
          }).toList(),
          'workAreas': p.workAreas?.map((a) => {
            'areaName': a.areaName,
            'advanceAmount': a.advanceAmount,
            'works': a.works?.map((w) => {
              'name': w.name,
              'quantity': w.quantity,
              'price': w.price,
              'isSelected': w.isSelected,
            }).toList(),
          }).toList(),
        }).toList(),

        'material_catalog': materialCatalogBox.values.map((m) => {
          'name': m.name,
          'quantity': m.quantity,
          'isSelected': m.isSelected,
        }).toList(),

        'work_catalog': workCatalogBox.values.map((w) => {
          'name': w.name,
          'quantity': w.quantity,
          'price': w.price,
          'isSelected': w.isSelected,
        }).toList(),
      };

      // 2. Stringify the content
      final String jsonString = jsonEncode(backupData);

      // 3. Temporarily cache the JSON document in the app storage
      final directory = await getTemporaryDirectory();
      final backupFile = File('${directory.path}/Shree_Electricals_Backup.json');
      await backupFile.writeAsString(jsonString);

      // 4. Share using the system dialog
      await Share.shareXFiles(
        [XFile(backupFile.path)],
        text: 'Shree Electricals Data Backup Archive',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Backup generation failed: $e")),
        );
      }
    }
  }

  /// Restores a previously created JSON file back into the new Hive Database structure
  static Future<void> importBackup(BuildContext context, Function onComplete) async {
    try {
      // 1. Pick file from device
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final File file = File(result.files.single.path!);
        final String jsonString = await file.readAsString();
        final Map<String, dynamic> backupData = jsonDecode(jsonString);

        final projectsBox = Hive.box<Project>('projects');
        final areasBox = Hive.box<Area>('areas');
        final materialCatalogBox = Hive.box<MaterialItem>('material_catalog');
        final workCatalogBox = Hive.box<WorkItem>('work_catalog');

        // 2. Restore Material Catalog
        if (backupData.containsKey('material_catalog')) {
          await materialCatalogBox.clear();
          for (var itemData in backupData['material_catalog']) {
            await materialCatalogBox.add(MaterialItem(
              name: itemData['name'],
              quantity: (itemData['quantity'] as num?)?.toDouble() ?? 0.0,
              isSelected: itemData['isSelected'] ?? false,
            ));
          }
        }

        // Restore Legacy Catalog if it exists (from old version of the app)
        if (backupData.containsKey('catalog') && !backupData.containsKey('material_catalog')) {
          await materialCatalogBox.clear();
          for (var itemData in backupData['catalog']) {
            await materialCatalogBox.add(MaterialItem(
              name: itemData['name'],
              quantity: (itemData['quantity'] as num?)?.toDouble() ?? 0.0,
              isSelected: itemData['isSelected'] ?? false,
            ));
          }
        }

        // 3. Restore Work Catalog
        if (backupData.containsKey('work_catalog')) {
          await workCatalogBox.clear();
          for (var itemData in backupData['work_catalog']) {
            await workCatalogBox.add(WorkItem(
              name: itemData['name'],
              quantity: (itemData['quantity'] as num?)?.toDouble() ?? 0.0,
              price: (itemData['price'] as num?)?.toDouble() ?? 0.0,
              isSelected: itemData['isSelected'] ?? false,
            ));
          }
        }

        // 4. Restore Client Projects and linked Dual Areas
        if (backupData.containsKey('projects')) {
          await projectsBox.clear();
          await areasBox.clear();

          for (var pData in backupData['projects']) {
            final newProject = Project(
              customerName: pData['name'],
              phoneNumber: pData['phone'] ?? '',
              location: pData['location'] ?? 'Not Specified',
              advanceAmount: (pData['advanceAmount'] as num?)?.toDouble() ?? 0.0,
              createdAt: pData['createdAt'] != null
                  ? DateTime.parse(pData['createdAt'] as String)
                  : DateTime.now(),
            );

            await projectsBox.add(newProject);

            newProject.materialAreas = HiveList(areasBox);
            newProject.workAreas = HiveList(areasBox);

            // Handle Material Areas
            if (pData['materialAreas'] != null) {
              for (var aData in pData['materialAreas']) {
                final newArea = Area(
                  areaName: aData['areaName'],
                  advanceAmount: (aData['advanceAmount'] as num?)?.toDouble() ?? 0.0,
                );
                await areasBox.add(newArea);

                if (aData['materials'] != null) {
                  newArea.materials = [];
                  for (var mData in aData['materials']) {
                    newArea.materials!.add(MaterialItem(
                      name: mData['name'],
                      quantity: (mData['quantity'] as num?)?.toDouble() ?? 0.0,
                      isSelected: mData['isSelected'] ?? false,
                    ));
                  }
                }
                await newArea.save();
                newProject.materialAreas!.add(newArea);
              }
            }

            // Handle Work Areas
            if (pData['workAreas'] != null) {
              for (var aData in pData['workAreas']) {
                final newArea = Area(
                  areaName: aData['areaName'],
                  advanceAmount: (aData['advanceAmount'] as num?)?.toDouble() ?? 0.0,
                );
                await areasBox.add(newArea);

                if (aData['works'] != null) {
                  newArea.works = [];
                  for (var wData in aData['works']) {
                    newArea.works!.add(WorkItem(
                      name: wData['name'],
                      quantity: (wData['quantity'] as num?)?.toDouble() ?? 0.0,
                      price: (wData['price'] as num?)?.toDouble() ?? 0.0,
                      isSelected: wData['isSelected'] ?? false,
                    ));
                  }
                }
                await newArea.save();
                newProject.workAreas!.add(newArea);
              }
            }

            // Legacy support for older backups that just had "areas"
            if (pData['areas'] != null && pData['materialAreas'] == null && pData['workAreas'] == null) {
              for (var aData in pData['areas']) {
                final newArea = Area(
                  areaName: aData['areaName'],
                  advanceAmount: (aData['advanceAmount'] as num?)?.toDouble() ?? 0.0,
                );
                await areasBox.add(newArea);

                if (aData['materials'] != null) {
                  newArea.materials = [];
                  for (var mData in aData['materials']) {
                    newArea.materials!.add(MaterialItem(
                      name: mData['name'],
                      quantity: (mData['quantity'] as num?)?.toDouble() ?? 0.0,
                      isSelected: mData['isSelected'] ?? false,
                    ));
                  }
                }
                await newArea.save();
                // Assign legacy areas to materials only to prevent breaking
                newProject.materialAreas!.add(newArea);
              }
            }

            await newProject.save();
          }
        }

        // 5. Trigger UI Refresh
        onComplete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Database restored successfully!")),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Restore failed: $e")),
        );
      }
    }
  }
}