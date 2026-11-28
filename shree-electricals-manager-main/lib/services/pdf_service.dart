import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/project_model.dart';
import '../models/bill_model.dart';

class PdfService {

  // 1. MATERIAL LIST PDF (No Pricing, Just Inventory)
  static Future<void> generateMaterialList(Project project) async {
    final pdf = pw.Document();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(30),
      header: (context) => _buildHeader(project, "MATERIAL LIST"),
      footer: (context) => _buildFooter(),
      build: (context) {
        List<pw.Widget> content = [];
        if (project.materialAreas != null) {
          for (var area in project.materialAreas!) {
            if (area.materials == null || area.materials!.isEmpty) continue;
            content.add(pw.SizedBox(height: 15));
            content.add(pw.Text("AREA: ${area.areaName.toUpperCase()}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.teal900)));
            content.add(pw.SizedBox(height: 5));

            final List<List<String>> tableData = [];
            for (int i = 0; i < area.materials!.length; i++) {
              tableData.add(['${i + 1}', area.materials![i].name, area.materials![i].quantity.toString()]);
            }

            content.add(pw.TableHelper.fromTextArray(
              headers: ['S/N', 'Material Item', 'Quantity'],
              headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.teal),
              data: tableData,
              cellAlignments: {0: pw.Alignment.center, 2: pw.Alignment.center},
            ));
          }
        }
        return content;
      },
    ));
    await _saveAndShare(pdf, project, 0, "Material_List");
  }

  // 2. WORK BILL PDF (Labor, Pricing, Finances, Dates)
  static Future<void> generateWorkBill(Project project, double grandTotal) async {
    final pdf = pw.Document();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(30),
      header: (context) => _buildHeader(project, "WORK INVOICE"),
      footer: (context) => _buildFooter(),
      build: (context) {
        List<pw.Widget> content = [];
        if (project.workAreas != null) {
          for (var area in project.workAreas!) {
            if (area.works == null || area.works!.isEmpty) continue;
            content.add(pw.SizedBox(height: 15));

            // NEW: Print Area Date if it exists
            String areaLabel = "AREA: ${area.areaName.toUpperCase()}";
            if (area.workDate != null) {
              areaLabel += " (Date: ${area.workDate!.day.toString().padLeft(2, '0')}/${area.workDate!.month.toString().padLeft(2, '0')}/${area.workDate!.year})";
            }
            content.add(pw.Text(areaLabel, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.indigo900)));
            content.add(pw.SizedBox(height: 5));

            final List<List<String>> tableData = [];
            for (int i = 0; i < area.works!.length; i++) {
              final w = area.works![i];
              tableData.add(['${i + 1}', w.name, w.quantity.toString(), "Rs. ${w.price.toStringAsFixed(2)}", "Rs. ${w.total.toStringAsFixed(2)}"]);
            }

            content.add(pw.TableHelper.fromTextArray(
              headers: ['S/N', 'Work Description', 'Qty', 'Rate', 'Amount'],
              headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo),
              data: tableData,
              cellAlignments: {0: pw.Alignment.center, 2: pw.Alignment.center, 3: pw.Alignment.centerRight, 4: pw.Alignment.centerRight},
            ));
          }
        }

        final balance = grandTotal - project.advanceAmount;
        content.add(pw.SizedBox(height: 20));
        content.add(pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
              pw.Text("Grand Total: Rs. ${grandTotal.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("Total Advance Paid: -Rs. ${project.advanceAmount.toStringAsFixed(2)}", style: const pw.TextStyle(color: PdfColors.green)),
              pw.Divider(thickness: 1),
              pw.Text("BALANCE DUE: Rs. ${balance.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
            ])
        ));

        return content;
      },
    ));
    await _saveAndShare(pdf, project, grandTotal, "Work_Bill");
  }

  // HELPERS
  static pw.Widget _buildHeader(Project project, String title) {
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text("SHREE ELECTRICALS", style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.indigo900)),
        pw.Text(title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))
      ]),
      pw.Divider(thickness: 1.5, color: PdfColors.indigo900),
      pw.SizedBox(height: 8),
      pw.Text("Client: ${project.customerName}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      pw.Text("Phone: ${project.phoneNumber} | Location: ${project.location}"),
      pw.SizedBox(height: 10),
    ]);
  }

  static pw.Widget _buildFooter() {
    return pw.Column(mainAxisSize: pw.MainAxisSize.min, children: [
      pw.Divider(),
      pw.Center(child: pw.Text("Elec Kuldip Sanjay Patole", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))),
      pw.Center(child: pw.Text("Mob.No.: 7709 775 013", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))),
    ]);
  }

  static Future<void> _saveAndShare(pw.Document pdf, Project project, double total, String prefix) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = "${prefix}_${project.customerName}_${DateTime.now().millisecondsSinceEpoch}.pdf";
    final file = File("${dir.path}/$fileName");
    final bytes = await pdf.save();
    await file.writeAsBytes(bytes);

    if (prefix == "Work_Bill") {
      final billsBox = Hive.box<SavedBill>('saved_bills');
      billsBox.add(SavedBill(customerName: project.customerName, fileName: fileName, filePath: file.path, generatedAt: DateTime.now(), totalAmount: total));
    }
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }
}