import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/customer.dart';

class PdfHelper {
  static Future<void> generate(Customer c, double total) async {
    final pdf = pw.Document();
    pdf.addPage(pw.Page(build: (context) => pw.Column(children: [
      pw.Text("Estimation: ${c.name}", style: pw.TextStyle(fontSize: 25)),
      pw.Divider(),
      ...c.items.map((i) => pw.Text("${i.description}: ₹${i.total}")),
      pw.Divider(),
      pw.Text("Grand Total: ₹$total", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
    ])));
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}