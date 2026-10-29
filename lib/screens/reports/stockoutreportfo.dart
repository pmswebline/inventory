import 'dart:io';

import 'package:excel/excel.dart' as exc;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/reports/stock_out_report_controller.dart';

class StockOutReportScreen extends StatefulWidget {
  const StockOutReportScreen({super.key});

  @override
  State<StockOutReportScreen> createState() => _StockOutReportScreenState();
}

class _StockOutReportScreenState extends State<StockOutReportScreen> {
  final ctrl = StockOutReportController();

  DateTime fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime toDate = DateTime.now();

  final TextEditingController _fromCtrl = TextEditingController();
  final TextEditingController _toCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fromCtrl.text = DateFormat('dd-MMM-yyyy').format(fromDate);
    _toCtrl.text = DateFormat('dd-MMM-yyyy').format(toDate);
  }

  void _onGenerate() async {
    ctrl.fromDate = fromDate;
    ctrl.toDate = toDate;

    // Reset filters before loading
    ctrl.selectedDepartment = null;
    ctrl.selectedItem = null;

    await ctrl.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Stock Out Report'),
        centerTitle: true,
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.file_download),
            label: const Text("Excel"),
            onPressed: exportToExcel,
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text("PDF"),
            onPressed: exportToPdf,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AnimatedBuilder(
              animation: ctrl,
              builder: (_, __) => _filterCard(),
            ),
            const SizedBox(height: 16),
            Expanded(child: _reportBody()),
          ],
        ),
      ),
    );
  }

  // ================= FILTER CARD =================
  Widget _filterCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(.05),
        //     blurRadius: 18,
        //     offset: const Offset(0, 6),
        //   ),
        // ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Report Filters",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 20,
            runSpacing: 18,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // ðŸ“… From Date
              _modernDateField('From Date', _fromCtrl, _pickFromDate),

              // ðŸ“… To Date
              _modernDateField('To Date', _toCtrl, _pickToDate),

              // ðŸ“Š Report Type
              SizedBox(
                width: 230,
                child: DropdownButtonFormField<String>(
                  initialValue: ctrl.reportType,
                  items: const [
                    DropdownMenuItem(
                      value: 'detail',
                      child: Text('Detail Report'),
                    ),
                    DropdownMenuItem(
                      value: 'summary',
                      child: Text('Summary Report'),
                    ),
                  ],
                  onChanged: (v) {
                    ctrl.reportType = v!;
                    ctrl.selectedDepartment = null;
                    ctrl.selectedItem = null;
                    ctrl.data = [];
                    ctrl.notifyListeners();
                  },
                  decoration: _modernInputDecoration('Report Type'),
                ),
              ),

              // ðŸ”Ž Detail Filters
              if (ctrl.reportType == 'detail' &&
                  ctrl.originalData.isNotEmpty) ...[
                // ðŸ¢ Department
                SizedBox(
                  width: 230,
                  child: DropdownButtonFormField<String?>(
                    initialValue: ctrl.selectedDepartment,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All Departments'),
                      ),
                      ...ctrl.departments.map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(d),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      ctrl.selectedDepartment = v;
                      ctrl.applyLocalFilter();
                    },
                    decoration: _modernInputDecoration('Department'),
                  ),
                ),

                // ðŸ“¦ Item
                SizedBox(
                  width: 230,
                  child: DropdownButtonFormField<String?>(
                    initialValue: ctrl.selectedItem,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All Items'),
                      ),
                      ...ctrl.items.map(
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Text(i),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      ctrl.selectedItem = v;
                      ctrl.applyLocalFilter();
                    },
                    decoration: _modernInputDecoration('Item'),
                  ),
                ),
              ],

              // â–¶ Generate Button
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Generate'),
                  onPressed: _onGenerate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modernDateField(
    String label,
    TextEditingController controller,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: 200,
      child: TextField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        decoration: _modernInputDecoration(label)
            .copyWith(prefixIcon: const Icon(Icons.calendar_today)),
      ),
    );
  }

  InputDecoration _modernInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  // ================= REPORT BODY =================
  Widget _reportBody() {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        if (ctrl.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (ctrl.data.isEmpty) {
          return const Center(
            child: Text(
              'Select date and click Generate',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return Column(
          children: [
            _summaryCard(),
            const SizedBox(height: 12),
            Expanded(child: _tableSection()),
          ],
        );
      },
    );
  }

  Widget _summaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _summaryChip(
                'Total Records', ctrl.data.length.toDouble(), Colors.blue),
            const SizedBox(width: 16),
            _summaryChip('Total Net', ctrl.totalNet, Colors.green),
          ],
        ),
      ),
    );
  }

  Map<String, List<dynamic>> get groupedByIssue {
    final map = <String, List<dynamic>>{};
    for (final item in ctrl.data) {
      final key = item['issue_no']?.toString() ?? 'Unknown';
      map.putIfAbsent(key, () => []);
      map[key]!.add(item);
    }
    return map;
  }

  Widget _tableSection() {
    if (ctrl.reportType == 'detail') {
      return _buildGroupedDetailSection();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.blueGrey.shade50),
          columns: _buildColumns(),
          rows: List.generate(
            ctrl.data.length,
            (i) => _buildRow(ctrl.data[i], i),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupedDetailSection() {
    final groups = groupedByIssue;
    if (groups.isEmpty) {
      return const Center(
        child: Text(
          'No Data Found',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView(
      children: groups.entries.map((entry) {
        final issueNo = entry.key;
        final items = entry.value;
        final first = items.first;
        final indentNo = (first['indent_no'] != null && first['indent_no'].toString().trim().isNotEmpty)
            ? first['indent_no'].toString()
            : '-';
        final issueDate = first['issue_date'] != null
            ? first['issue_date'].toString().split('T')[0]
            : '';
        final dept = first['department']?.toString() ?? '';
        final issueTotal = items.fold<double>(
          0,
          (sum, i) => sum + (double.tryParse(i['net_amount'].toString()) ?? 0),
        );
        final issueQty = items.fold<double>(
          0,
          (sum, i) => sum + (double.tryParse(i['qty'].toString()) ?? 0),
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 0.5,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Group Header: Issue No, Indent No, Date, Dept, Issue Net
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _infoBadge(Icons.receipt_long, "Issue No", issueNo, Colors.indigo),
                        _infoBadge(Icons.assignment, "Indent No", indentNo, Colors.teal),
                        if (issueDate.isNotEmpty)
                          _infoBadge(Icons.calendar_today, "Date", issueDate, Colors.blueGrey),
                        if (dept.isNotEmpty)
                          _infoBadge(Icons.business, "Dept", dept, Colors.deepPurple),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.green.shade300),
                      ),
                      child: Text(
                        "Issue Net: ₹${issueTotal.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),

                // Table of items for this issue
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(Colors.blueGrey.shade50),
                    columns: const [
                      DataColumn(label: Text('Item')),
                      DataColumn(label: Text('Brand')),
                      DataColumn(label: Text('Unit')),
                      DataColumn(label: Text('Qty')),
                      DataColumn(label: Text('Rate')),
                      DataColumn(label: Text('Amount')),
                      DataColumn(label: Text('GST %')),
                      DataColumn(label: Text('GST')),
                      DataColumn(label: Text('Net')),
                    ],
                    rows: items.map((e) {
                      return DataRow(
                        cells: [
                          DataCell(Text(e['item_name'] ?? '')),
                          DataCell(Text(e['brand'] ?? '')),
                          DataCell(Text(e['unit'] ?? '')),
                          DataCell(Text(e['qty']?.toString() ?? '0')),
                          DataCell(Text(double.parse(e['rate'].toString()).toStringAsFixed(2))),
                          DataCell(Text(double.parse(e['amount'].toString()).toStringAsFixed(2))),
                          DataCell(Text(double.parse(e['tax'].toString()).toStringAsFixed(2))),
                          DataCell(Text(double.parse(e['gst'].toString()).toStringAsFixed(2))),
                          DataCell(Text(
                            double.parse(e['net_amount'].toString()).toStringAsFixed(2),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          )),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    "Items: ${items.length}  |  Total Qty: ${issueQty.toStringAsFixed(2)}  |  Total Net: ₹${issueTotal.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _infoBadge(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            "$label: ",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  List<DataColumn> _buildColumns() {
    if (ctrl.reportType == 'summary') {
      return const [
        DataColumn(label: Text('Item')),
        DataColumn(label: Text('Brand')),
        DataColumn(label: Text('Unit')),
        DataColumn(label: Text('Total Qty')),
        DataColumn(label: Text('Avg Rate')),
        DataColumn(label: Text('Amount')),
        DataColumn(label: Text('GST %')),
        DataColumn(label: Text('GST')),
        DataColumn(label: Text('Net')),
      ];
    }

    return const [
      DataColumn(label: Text('Item')),
      DataColumn(label: Text('Brand')),
      DataColumn(label: Text('Unit')),
      DataColumn(label: Text('Qty')),
      DataColumn(label: Text('Rate')),
      DataColumn(label: Text('Amount')),
      DataColumn(label: Text('GST %')),
      DataColumn(label: Text('GST')),
      DataColumn(label: Text('Net')),
      DataColumn(label: Text('Department')),
    ];
  }

  DataRow _buildRow(dynamic e, int index) {
    return DataRow(
      color: WidgetStateProperty.all(
          index.isEven ? Colors.grey.shade50 : Colors.white),
      cells: ctrl.reportType == 'summary'
          ? [
              DataCell(Text(e['item_name'] ?? '')),
              DataCell(Text(e['brand'] ?? '')),
              DataCell(Text(e['unit'] ?? '')),
              DataCell(Text(e['total_qty'].toString())),
              DataCell(Text(
                  double.parse(e['avg_rate'].toString()).toStringAsFixed(2))),
              DataCell(Text(double.parse(e['total_amount'].toString())
                  .toStringAsFixed(2))),
              DataCell(
                  Text(double.parse(e['tax'].toString()).toStringAsFixed(2))),
              DataCell(
                  Text(double.parse(e['gst'].toString()).toStringAsFixed(2))),
              DataCell(Text(
                double.parse(e['net_amount'].toString()).toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.bold),
              )),
            ]
          : [
              DataCell(Text(e['item_name'] ?? '')),
              DataCell(Text(e['brand'] ?? '')),
              DataCell(Text(e['unit'] ?? '')),
              DataCell(Text(e['qty'].toString())),
              DataCell(
                  Text(double.parse(e['rate'].toString()).toStringAsFixed(2))),
              DataCell(Text(
                  double.parse(e['amount'].toString()).toStringAsFixed(2))),
              DataCell(
                  Text(double.parse(e['tax'].toString()).toStringAsFixed(2))),
              DataCell(
                  Text(double.parse(e['gst'].toString()).toStringAsFixed(2))),
              DataCell(Text(
                double.parse(e['net_amount'].toString()).toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.w600),
              )),
              DataCell(Text(e['department'] ?? '')),
            ],
    );
  }

  Widget _dateField(
      String label, TextEditingController controller, VoidCallback onTap) {
    return SizedBox(
      width: 180,
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _summaryChip(String label, double value, Color color) {
    return Chip(
      backgroundColor: color.withOpacity(.15),
      label: Text(
        '$label : ${value.toStringAsFixed(2)}',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Future<void> _pickFromDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: fromDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      setState(() {
        fromDate = d;
        _fromCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
      });
    }
  }

  Future<void> _pickToDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: toDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      setState(() {
        toDate = d;
        _toCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
      });
    }
  }

  Future<void> exportToExcel() async {
    final excel = exc.Excel.createExcel();
    final sheet = excel['Stock Out Report'];

    int row = 0;

    // ===== Title =====
    sheet
        .cell(exc.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        .value = exc.TextCellValue('STOCK OUT REPORT');

    row++;

    sheet
            .cell(exc.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
            .value =
        exc.TextCellValue(
            'From: ${DateFormat('dd-MMM-yyyy').format(fromDate)}  '
            'To: ${DateFormat('dd-MMM-yyyy').format(toDate)}');

    row += 2;

    final columns = ctrl.reportType == 'summary'
        ? [
            "Item",
            "Brand",
            "Unit",
            "Total Qty",
            "Avg Rate",
            "Amount",
            "GST %",
            "GST",
            "Net"
          ]
        : [
            "Issue No",
            "Indent No",
            "Date",
            "Department",
            "Item",
            "Brand",
            "Unit",
            "Qty",
            "Rate",
            "Amount",
            "GST %",
            "GST",
            "Net"
          ];

    // ===== Header =====
    for (int i = 0; i < columns.length; i++) {
      final cell = sheet
          .cell(exc.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: row));

      cell.value = exc.TextCellValue(columns[i]);
      cell.cellStyle = exc.CellStyle(
        bold: true,
        fontColorHex: exc.ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: exc.ExcelColor.fromHexString('#305496'),
      );
    }

    row++;

    // ===== Data =====
    for (int i = 0; i < ctrl.data.length; i++) {
      final e = ctrl.data[i];

      final bgColor = i.isEven
          ? exc.ExcelColor.fromHexString('#FFFFFF')
          : exc.ExcelColor.fromHexString('#F2F2F2');

      void setCell(int col, dynamic value) {
        final cell = sheet.cell(
            exc.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
        cell.value = value;
        cell.cellStyle = exc.CellStyle(backgroundColorHex: bgColor);
      }

      if (ctrl.reportType == 'summary') {
        setCell(0, exc.TextCellValue(e['item_name'] ?? ''));
        setCell(1, exc.TextCellValue(e['brand'] ?? ''));
        setCell(2, exc.TextCellValue(e['unit'] ?? ''));
        setCell(
            3, exc.DoubleCellValue(double.parse(e['total_qty'].toString())));
        setCell(4, exc.DoubleCellValue(double.parse(e['avg_rate'].toString())));
        setCell(
            5, exc.DoubleCellValue(double.parse(e['total_amount'].toString())));
        setCell(6, exc.DoubleCellValue(double.parse(e['tax'].toString())));
        setCell(7, exc.DoubleCellValue(double.parse(e['gst'].toString())));
        setCell(
            8, exc.DoubleCellValue(double.parse(e['net_amount'].toString())));
      } else {
        setCell(0, exc.TextCellValue(e['issue_no']?.toString() ?? ''));
        setCell(1, exc.TextCellValue(e['indent_no']?.toString() ?? '-'));
        setCell(2, exc.TextCellValue(e['issue_date'] != null ? e['issue_date'].toString().split('T')[0] : ''));
        setCell(3, exc.TextCellValue(e['department'] ?? ''));
        setCell(4, exc.TextCellValue(e['item_name'] ?? ''));
        setCell(5, exc.TextCellValue(e['brand'] ?? ''));
        setCell(6, exc.TextCellValue(e['unit'] ?? ''));
        setCell(7, exc.DoubleCellValue(double.tryParse(e['qty'].toString()) ?? 0));
        setCell(8, exc.DoubleCellValue(double.tryParse(e['rate'].toString()) ?? 0));
        setCell(9, exc.DoubleCellValue(double.tryParse(e['amount'].toString()) ?? 0));
        setCell(10, exc.DoubleCellValue(double.tryParse(e['tax'].toString()) ?? 0));
        setCell(11, exc.DoubleCellValue(double.tryParse(e['gst'].toString()) ?? 0));
        setCell(12, exc.DoubleCellValue(double.tryParse(e['net_amount'].toString()) ?? 0));
      }

      row++;
    }

    row++;

    // ===== Total Net =====
    sheet
        .cell(exc.CellIndex.indexByColumnRow(
            columnIndex: columns.length - 2, rowIndex: row))
        .value = exc.TextCellValue('Total');

    sheet
        .cell(exc.CellIndex.indexByColumnRow(
            columnIndex: columns.length - 1, rowIndex: row))
        .value = exc.DoubleCellValue(ctrl.totalNet);

    // ===== Save File =====
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
        '${dir.path}/StockOut_${DateTime.now().millisecondsSinceEpoch}.xlsx');

    await file.writeAsBytes(excel.encode()!);
    await OpenFile.open(file.path);
  }

  Future<void> exportToPdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.portrait,
        margin: const pw.EdgeInsets.all(24),
        header: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Stock Out Report',
                style:
                    pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Text('From: ${DateFormat('dd-MMM-yyyy').format(fromDate)} '
                'To: ${DateFormat('dd-MMM-yyyy').format(toDate)}'),
          ],
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ),
        build: (context) {
          final columns = ctrl.reportType == 'summary'
              ? [
                  "Item",
                  "Brand",
                  "Unit",
                  "Total Qty",
                  "Avg Rate",
                  "Amount",
                  "Tax",
                  "Gst",
                  "Net"
                ]
              : [
                  "Issue No",
                  "Indent No",
                  "Item",
                  "Brand",
                  "Unit",
                  "Qty",
                  "Rate",
                  "Amount",
                  "GST",
                  "Net",
                  "Dept"
                ];

          return [
            pw.Table.fromTextArray(
              headers: columns,
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.blueGrey700),
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              data: ctrl.data.map((e) {
                if (ctrl.reportType == 'summary') {
                  return [
                    e['item_name'] ?? '',
                    e['brand'] ?? '',
                    e['unit'] ?? '',
                    e['total_qty'].toString(),
                    double.parse(e['avg_rate'].toString()).toStringAsFixed(2),
                    double.parse(e['total_amount'].toString())
                        .toStringAsFixed(2),
                    double.parse(e['tax'].toString()).toStringAsFixed(2),
                    double.parse(e['gst'].toString()).toStringAsFixed(2),
                    double.parse(e['net_amount'].toString()).toStringAsFixed(2),
                  ];
                } else {
                  return [
                    e['issue_no']?.toString() ?? '',
                    e['indent_no']?.toString() ?? '-',
                    e['item_name'] ?? '',
                    e['brand'] ?? '',
                    e['unit'] ?? '',
                    e['qty'].toString(),
                    double.parse(e['rate'].toString()).toStringAsFixed(2),
                    double.parse(e['amount'].toString()).toStringAsFixed(2),
                    double.parse(e['gst'].toString()).toStringAsFixed(2),
                    double.parse(e['net_amount'].toString()).toStringAsFixed(2),
                    e['department'] ?? '',
                  ];
                }
              }).toList(),
            ),
            pw.SizedBox(height: 12),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Total Net : ${ctrl.totalNet.toStringAsFixed(2)}',
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
              ),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
}
