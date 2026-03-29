import 'package:flutter/material.dart';
import '../models/client_data_model.dart';
import '../services/pdf_service.dart';

class ReviewScreenWithData extends StatefulWidget {
  final ClientData data;

  const ReviewScreenWithData({super.key, required this.data});

  @override
  State<ReviewScreenWithData> createState() => _ReviewScreenWithDataState();
}

class _ReviewScreenWithDataState extends State<ReviewScreenWithData> {
  late ClientData data;

  final nameController = TextEditingController();
  final fatherController = TextEditingController();
  final panController = TextEditingController();
  final dobController = TextEditingController();
  final ayController = TextEditingController();
  final businessNatureController = TextEditingController();

  final businessIncomeController = TextEditingController();
  final otherIncomeController = TextEditingController();
  final deduction80cController = TextEditingController();
  final tdsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    data = widget.data;

    nameController.text = data.name;
    fatherController.text = data.fatherName;
    panController.text = data.pan;
    dobController.text = data.dob;
    ayController.text = data.ay;
    businessNatureController.text = data.businessNature;

    businessIncomeController.text = data.businessIncome.toString();
    otherIncomeController.text = data.otherIncome.toString();
    deduction80cController.text = data.deduction80c.toString();
    tdsController.text = data.tds.toString();

    _bindListeners();
  }

  void _bindListeners() {
    nameController.addListener(() {
      setState(() => data.name = nameController.text);
    });
    fatherController.addListener(() {
      setState(() => data.fatherName = fatherController.text);
    });
    panController.addListener(() {
      setState(() => data.pan = panController.text.toUpperCase());
    });
    dobController.addListener(() {
      setState(() => data.dob = dobController.text);
    });
    ayController.addListener(() {
      setState(() => data.ay = ayController.text);
    });
    businessNatureController.addListener(() {
      setState(() => data.businessNature = businessNatureController.text);
    });

    businessIncomeController.addListener(() {
      setState(() => data.businessIncome = _toDouble(businessIncomeController.text));
    });
    otherIncomeController.addListener(() {
      setState(() => data.otherIncome = _toDouble(otherIncomeController.text));
    });
    deduction80cController.addListener(() {
      setState(() => data.deduction80c = _toDouble(deduction80cController.text));
    });
    tdsController.addListener(() {
      setState(() => data.tds = _toDouble(tdsController.text));
    });
  }

  double _toDouble(String value) {
    return double.tryParse(value.replaceAll(',', '').trim()) ?? 0;
  }

  String _money(double value) {
    return value.toStringAsFixed(2);
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    fatherController.dispose();
    panController.dispose();
    dobController.dispose();
    ayController.dispose();
    businessNatureController.dispose();
    businessIncomeController.dispose();
    otherIncomeController.dispose();
    deduction80cController.dispose();
    tdsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double balanceTax =
        (data.incomeTax - data.rebate87a).clamp(0, double.infinity).toDouble();
    final double cess = balanceTax * 0.04;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Review Computation Data',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () async {
                await PdfService.printComputation(data);
              },
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Print / PDF'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _sectionCard(
                      title: 'Client Details',
                      child: Column(
                        children: [
                          _field('Name', nameController),
                          const SizedBox(height: 12),
                          _field('Father Name', fatherController),
                          const SizedBox(height: 12),
                          _field('PAN No.', panController),
                          const SizedBox(height: 12),
                          _field('Date of Birth', dobController),
                          const SizedBox(height: 12),
                          _field('Assessment Year', ayController),
                          const SizedBox(height: 12),
                          _field('Nature of Business', businessNatureController),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _sectionCard(
                      title: 'Income Details',
                      child: Column(
                        children: [
                          _field('Business Income', businessIncomeController),
                          const SizedBox(height: 12),
                          _field('Other Source Income', otherIncomeController),
                          const SizedBox(height: 12),
                          _field('Deduction u/s 80C', deduction80cController),
                          const SizedBox(height: 12),
                          _field('TDS / Tax Paid', tdsController),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 4,
              child: Container(
                height: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.name.isEmpty ? 'CLIENT NAME' : data.name.toUpperCase(),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text('Father Name: ${data.fatherName}'),
                      Text('PAN: ${data.pan}'),
                      Text('DOB: ${data.dob}'),
                      Text('A.Y.: ${data.ay}'),
                      Text('Nature of Business: ${data.businessNature}'),
                      const SizedBox(height: 24),
                      const Text(
                        'COMPUTATION OF INCOME',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      Text('INCOME FROM HEAD BUSINESS      ${_money(data.businessIncome)}'),
                      const SizedBox(height: 8),
                      Text('INCOME FROM HEAD OTHER SOURCES ${_money(data.otherIncome)}'),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(
                        'TOTAL INCOME                   ${_money(data.totalIncome)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text('LESS REBATE U/s 80C            ${_money(data.deduction80c)}'),
                      const SizedBox(height: 8),
                      Text(
                        'BALANCE INCOME                 ${_money(data.taxableIncome)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'TAX CALCULATION',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 16),
                      Text('INCOME TAX                     ${_money(data.incomeTax)}'),
                      const SizedBox(height: 8),
                      Text('REBATE U/s 87A                ${_money(data.rebate87a)}'),
                      const SizedBox(height: 8),
                      Text('BALANCE TAX                    ${_money(balanceTax)}'),
                      const SizedBox(height: 8),
                      Text('CESS                           ${_money(cess)}'),
                      const SizedBox(height: 8),
                      Text('TAX / TDS PAID                 ${_money(data.tds)}'),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(
                        'REFUND / PAYABLE               ${_money(data.payableOrRefund)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}