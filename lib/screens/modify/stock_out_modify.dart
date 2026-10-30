import '../../core/auth/token_storage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/issue_controller.dart';
import '../../controllers/modify/issue_modify_controller.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../models/common/property_info_model.dart' show PropertyInfo;
import '../../models/inventory/stock_location_model.dart';
import '../../widgets/scrollable_data_table.dart';

class IssueModifyScreen extends StatefulWidget {
  const IssueModifyScreen({super.key});

  @override
  State<IssueModifyScreen> createState() => _IssueModifyScreenState();
}

class _IssueModifyScreenState extends State<IssueModifyScreen> {
  final ctrl = IssueModifyController();
  final issueCtrl = IssueController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';
  DateTime selectedDate = DateTime.now();
  final dateCtrl = TextEditingController();
  PropertyInfo? propertyInfo;

  int? issueId;
  String? selectedIssueNo;
  StockLocationdata? selectedDepartment;

  List items = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    dateCtrl.text = DateFormat('dd-MMM-yyyy').format(selectedDate);
    _initLoad();
  }

  Future<void> _initLoad() async {
    setState(() => isLoading = true);
    await issueCtrl.getdepartment();
    await propertyCtrl.load();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });
    propertyInfo = propertyCtrl.data;
    await _loadIssues();
    setState(() => isLoading = false);
  }

  Future<void> _loadIssues() async {
    final date = DateFormat('yyyy-MM-dd').format(selectedDate);
    setState(() => isLoading = true);
    await ctrl.loadIssueByDate(date);
    setState(() {
      isLoading = false;
      if (issueId != null && !ctrl.issues.any((e) => e['id'] == issueId)) {
        issueId = null;
        selectedIssueNo = null;
        items = [];
        selectedDepartment = null;
      }
    });
  }

  Future<void> _loadDetails(int id, String issueNo) async {
    setState(() {
      issueId = id;
      selectedIssueNo = issueNo;
      isLoading = true;
    });

    await ctrl.loadIssueDetails(id);

    items = List.from(ctrl.items);

    final dept = ctrl.issueDetails['department'];

    try {
      selectedDepartment = issueCtrl.departments.firstWhere(
        (d) => d.locationName == dept,
      );
    } catch (e) {
      selectedDepartment = null;
    }

    setState(() => isLoading = false);
  }

  double get total {
    double t = 0;
    for (var i in items) {
      t += (double.tryParse(i['qty'].toString()) ?? 0) *
          (double.tryParse(i['rate'].toString()) ?? 0);
    }
    return t;
  }
  double get totalTax => items.fold<double>(0, (sum, item) {
        final amount = (double.tryParse(item['qty'].toString()) ?? 0) *
            (double.tryParse(item['rate'].toString()) ?? 0);
        final tax = double.tryParse(item['tax']?.toString() ?? '') ?? 0;
        return sum + amount * tax / 100;
      });
  double get netTotal => total + totalTax;

  Future<void> _save() async {
    try {
      if (issueId == null) {
        _msg("Please select an Issue first");
        return;
      }

      if (items.isEmpty) {
        _msg("At least one item is required");
        return;
      }

      await ctrl.modifyIssue(
        id: issueId!,
        department: selectedDepartment?.locationName ?? '',
        items: items,
      );

      _msg("Issue Updated Successfully");
      await _loadIssues();
      if (issueId != null) {
        await _loadDetails(issueId!, selectedIssueNo ?? '');
      }
    } catch (e) {
      _msg(e.toString());
    }
  }

  void _msg(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  void _reprint() {
    if (issueId == null) {
      _msg("Select Issue");
      return;
    }
    _printIssue();
  }

  Future<void> _printIssue() async {
    final pdf = pw.Document();
    final property = propertyCtrl.data;
    final issue = ctrl.issueDetails;
    final issueDate = DateTime.tryParse(issue['issue_date'] ?? '') ?? DateTime.now();
    final subTotal = total;
    final gstTotal = totalTax;
    final grandTotal = netTotal;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      property?.propertyName ?? '',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(property?.address ?? ""),
                    pw.Text("GSTIN: ${property?.gstNo ?? ""}"),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                ),
                child: pw.Text(
                  "STOCK ISSUE SLIP",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Issue No: ${issue['issue_no']}"),
                  pw.Text(
                    "Date: ${DateFormat('dd-MMM-yyyy').format(issueDate)}",
                  ),
                  pw.Text(
                    "Department: ${selectedDepartment?.locationName ?? issue['department']}",
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Issue Type: ${issue['issue_type'] ?? ''}"),
                  pw.Text("Request ID: ${issue['open_request_no'] ?? ''}"),
                  pw.Text("Status: ${issue['status'] ?? ''}"),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(25),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(1),
              4: const pw.FlexColumnWidth(1),
              5: const pw.FlexColumnWidth(1),
              6: const pw.FlexColumnWidth(1),
              7: const pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _cell("S.No", bold: true),
                  _cell("Item"),
                  _cell("Brand"),
                  _cell("Unit"),
                  _cell("Qty"),
                  _cell("Rate"),
                  _cell("Tax %"),
                  _cell("Amount (Incl. Tax)"),
                ],
              ),
              ...List.generate(items.length, (i) {
                final r = items[i];
                final qty = double.tryParse(r['qty'].toString()) ?? 0;
                final rate = double.tryParse(r['rate'].toString()) ?? 0;
                final tax = double.tryParse(r['tax']?.toString() ?? '') ?? 0;
                final amount = qty * rate;
                final netAmount = amount * (1 + tax / 100);
                final brand = r['brand'] ?? (r['item_master'] != null ? r['item_master']['brand'] : '') ?? '';

                return pw.TableRow(
                  children: [
                    _cell("${i + 1}"),
                    _cell(r['item_name'] ?? r['item_master']?['item_name'] ?? ''),
                    _cell(brand.toString()),
                    _cell(r['unit'] ?? r['item_master']?['unit'] ?? ""),
                    _cell(qty.toString()),
                    _cell(rate.toStringAsFixed(2)),
                    _cell(tax.toStringAsFixed(2)),
                    _cell(netAmount.toStringAsFixed(2)),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 250,
              child: pw.Column(
                children: [
                  _total("Sub Total", subTotal),
                  _total("Tax", gstTotal),
                  pw.Divider(),
                  _total("Net Amount", grandTotal, bold: true),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 40),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(children: [
                pw.Text("Store Incharge"),
                pw.SizedBox(height: 30),
              ]),
              pw.Column(children: [
                pw.Text("Authorized Signatory"),
                pw.SizedBox(height: 30),
              ]),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _total(String label, double value, {bool bold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value.toStringAsFixed(2),
          style: pw.TextStyle(
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }

  // ================= UI BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Modify Issue"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _headerCard(),
            const SizedBox(height: 12),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  /// 1 SIDE: DOCUMENTS LIST
                  Expanded(
                    flex: 2,
                    child: _documentsCard(),
                  ),
                  const SizedBox(width: 12),

                  /// 2ND SIDE: ITEMS ON CHECK
                  Expanded(
                    flex: 4,
                    child: _itemsTableCard(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _footer(),
          ],
        ),
      ),
    );
  }

  // ================= HEADER CARD =================
  Widget _headerCard() {
    return _card(
      title: 'Search Stock Issues',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _dateField(),
          FilledButton.icon(
            icon: const Icon(Icons.search),
            onPressed: _loadIssues,
            label: const Text('Search'),
          ),
          if (selectedDepartment != null || issueCtrl.departments.isNotEmpty)
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<StockLocationdata>(
                initialValue: selectedDepartment,
                decoration: const InputDecoration(
                  labelText: "Department",
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: issueCtrl.departments.map((d) {
                  return DropdownMenuItem(
                    value: d,
                    child: Text(d.locationName),
                  );
                }).toList(),
                onChanged: (v) {
                  setState(() {
                    selectedDepartment = v;
                  });
                },
              ),
            ),
          _amountChip('Issues Found', ctrl.issues.length.toDouble()),
          if (issueId != null) ...[
            _amountChip('Subtotal', total),
            _amountChip('Tax', totalTax),
            _amountChip('Net Total', netTotal),
          ],
        ],
      ),
    );
  }

  // ================= DOCUMENTS CARD (LEFT) =================
  Widget _documentsCard() {
    return _card(
      title: 'Documents (${ctrl.issues.length})',
      isExpanded: true,
      child: ctrl.issues.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No issues found for this date',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          : ListView.separated(
              itemCount: ctrl.issues.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final issue = ctrl.issues[index];
                final id = int.tryParse(issue['id'].toString()) ?? 0;
                final isSelected = issueId == id;

                return InkWell(
                  onTap: () => _loadDetails(id, issue['issue_no'] ?? ''),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFE8F0FE) : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade200,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.check_circle : Icons.outbox_outlined,
                          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade600,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                issue['issue_no'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Dept: ${issue['department'] ?? 'General'}",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  // ================= ITEMS TABLE CARD (RIGHT) =================
  Widget _itemsTableCard() {
    return _card(
      title: issueId != null
          ? 'Items for $selectedIssueNo (${items.length})'
          : 'Document Items',
      isExpanded: true,
      child: issueId == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app_outlined, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    "Select an Issue from the left list to view and edit items",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          : items.isEmpty
              ? const Center(
                  child: Text("No items in this issue", style: TextStyle(color: Colors.grey)),
                )
              : ScrollableDataTable(child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                      columnSpacing: 24,
                      columns: const [
                        DataColumn(label: Text("S.No")),
                        DataColumn(label: Text("Item")),
                        DataColumn(label: Text("Brand")),
                        DataColumn(label: Text("Unit")),
                        DataColumn(label: Text("Qty")),
                        DataColumn(label: Text("Rate")),
                        DataColumn(label: Text("Tax %")),
                        DataColumn(label: Text("Amount (Incl. Tax)")),
                        DataColumn(label: Text("Action")),
                      ],
                      rows: List.generate(items.length, (i) {
                        final item = items[i];
                        final itemName = item['item_name'] ?? (item['item_master'] != null ? item['item_master']['item_name'] : '');
                        final brand = item['brand'] ?? (item['item_master'] != null ? item['item_master']['brand'] : '') ?? '';
                        final unit = item['unit'] ?? (item['item_master'] != null ? item['item_master']['unit'] : '');
                        final qty = double.tryParse(item['qty'].toString()) ?? 0;
                        final rate = double.tryParse(item['rate'].toString()) ?? 0;
                        final tax = double.tryParse(item['tax']?.toString() ?? '') ?? 0;
                        final amount = qty * rate;
                        final netAmount = amount * (1 + tax / 100);

                        return DataRow(
                          color: WidgetStateProperty.resolveWith(
                            (states) => i.isEven ? const Color(0xFFFAFAFA) : Colors.white,
                          ),
                          cells: [
                            DataCell(Text("${i + 1}")),
                            DataCell(Text(itemName.toString(), style: const TextStyle(fontWeight: FontWeight.w500))),
                            DataCell(Text(brand.toString())),
                            DataCell(Text(unit.toString())),
                            DataCell(
                              SizedBox(
                                width: 85,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: TextFormField(
                                    initialValue: item['qty'].toString(),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                    onChanged: (v) {
                                      item['qty'] = double.tryParse(v) ?? 0;
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              SizedBox(
                                width: 95,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: TextFormField(
                                    initialValue: item['rate'].toString(),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                    onChanged: (v) {
                                      item['rate'] = double.tryParse(v) ?? 0;
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ),
                            DataCell(Text(tax.toStringAsFixed(2))),
                            DataCell(
                              Text(
                                netAmount.toStringAsFixed(2),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                tooltip: "Remove Item",
                                onPressed: () {
                                  if (items.length == 1) {
                                    _msg("At least one item is required");
                                    return;
                                  }
                                  setState(() {
                                    items.removeAt(i);
                                  });
                                },
                              ),
                            ),
                          ],
                        );
                      }),
                    )),
    );
  }

  // ================= FOOTER =================
  Widget _footer() {
    return Row(
      children: [
        const Spacer(),
        if (issueId != null) ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text('Reprint Issue'),
            onPressed: _reprint,
          ),
          const SizedBox(width: 12),
        ],
        FilledButton.icon(
          icon: const Icon(Icons.save),
          label: const Text('Save Changes'),
          onPressed: issueId == null ? null : _save,
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }

  // ================= HELPERS =================
  Widget _card({String? title, required Widget child, bool isExpanded = false}) => Material(
        color: Colors.white,
        elevation: 1,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (title != null) ...[
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Divider(),
              ],
              isExpanded ? Expanded(child: child) : child,
            ],
          ),
        ),
      );

  Widget _dateField() => SizedBox(
        width: 170,
        child: TextField(
          controller: dateCtrl,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Date',
            border: OutlineInputBorder(),
            isDense: true,
            suffixIcon: Icon(Icons.calendar_today, size: 18),
          ),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (d != null) {
              setState(() {
                selectedDate = d;
                dateCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
              });
              await _loadIssues();
            }
          },
        ),
      );

  Widget _amountChip(String label, double value) => Chip(
        backgroundColor: Colors.blue.shade50,
        side: BorderSide(color: Colors.blue.shade200),
        label: Text(
          '$label: ${value.toStringAsFixed(2)}',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800),
        ),
      );
}
