import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/client_data_model.dart';

class PdfService {
  static Future<void> printComputation(ClientData data) async {
    final pdf = pw.Document();

    final double balanceTax =
        (data.incomeTax - data.rebate87a).clamp(0, double.infinity).toDouble();
    final double cess = balanceTax * 0.04;

    pdf.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(
          margin: pw.EdgeInsets.all(32),
        ),
        build: (context) => [
          pw.Text(
            'DALVIR SINGH ADV.',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text('PH. NO. 98550-26130'),
          pw.SizedBox(height: 20),

          pw.Text(
            data.name.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text('Father Name: ${data.fatherName}'),
          pw.Text('PAN No.: ${data.pan}'),
          pw.Text('Date of Birth: ${data.dob}'),
          pw.Text('Assessment Year: ${data.ay}'),
          pw.Text('Nature of Business: ${data.businessNature}'),

          pw.SizedBox(height: 28),

          pw.Text(
            'COMPUTATION OF INCOME',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 14),

          _line('INCOME FROM HEAD BUSINESS', _money(data.businessIncome)),
          _line('INCOME FROM HEAD OTHER SOURCES', _money(data.otherIncome)),
          pw.Divider(),
          _line('TOTAL INCOME', _money(data.totalIncome), bold: true),
          _line('LESS REBATE U/s 80C', _money(data.deduction80c)),
          _line('BALANCE INCOME', _money(data.taxableIncome), bold: true),

          pw.SizedBox(height: 28),

          pw.Text(
            'TAX CALCULATION',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 14),

          _line('INCOME TAX', _money(data.incomeTax)),
          _line('REBATE U/s 87A', _money(data.rebate87a)),
          _line('BALANCE TAX', _money(balanceTax)),
          _line('CESS', _money(cess)),
          _line('TAX / TDS PAID', _money(data.tds)),
          pw.Divider(),
          _line('REFUND / PAYABLE', _money(data.payableOrRefund), bold: true),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _line(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  static String _money(double value) {
    return value.toStringAsFixed(2);
  }
}