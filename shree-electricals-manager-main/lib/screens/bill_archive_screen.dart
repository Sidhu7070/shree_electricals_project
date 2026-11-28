import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:printing/printing.dart';
import 'package:estimation/models/bill_model.dart';
import 'package:estimation/utils/color_theme.dart';

class BillArchiveScreen extends StatefulWidget {
  const BillArchiveScreen({super.key});

  @override
  State<BillArchiveScreen> createState() => _BillArchiveScreenState();
}

class _BillArchiveScreenState extends State<BillArchiveScreen> {
  void _deleteBill(Box<SavedBill> box, int index, SavedBill bill) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          "Delete Invoice Record",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          "Delete invoice record for ${bill.customerName} permanently?",
          style: const TextStyle(color: appTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: appRed),
            onPressed: () async {
              final file = File(bill.filePath);
              if (await file.exists()) {
                await file.delete();
              }
              box.deleteAt(index);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final billsBox = Hive.box<SavedBill>('saved_bills');

    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(title: const Text("Bill Archives")),
      body: ValueListenableBuilder(
        valueListenable: billsBox.listenable(),
        builder: (context, Box<SavedBill> box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 48, color: appTextSecondary),
                  SizedBox(height: 12),
                  Text(
                    "No archived bills yet",
                    style: TextStyle(
                      color: appTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Generated PDF invoices will appear here.",
                    style: TextStyle(color: appTextSecondary, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: box.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final bill = box.getAt(index)!;
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    final file = File(bill.filePath);
                    if (await file.exists()) {
                      await Printing.sharePdf(
                        bytes: await file.readAsBytes(),
                        filename: bill.fileName,
                      );
                    } else if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("PDF file has been moved or deleted."),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: appGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.picture_as_pdf_outlined, color: appGreen, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bill.customerName,
                                style: const TextStyle(
                                  color: appTextPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "Amount: ₹${bill.totalAmount.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  color: appTextSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: "Delete Invoice",
                          icon: const Icon(Icons.delete_outline_rounded, color: appRed, size: 21),
                          onPressed: () => _deleteBill(box, index, bill),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
