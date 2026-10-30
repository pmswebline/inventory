import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/issue_controller.dart';
import '../../controllers/modify/request_modify-controller.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../core/api/api_client.dart';
import '../../core/auth/token_storage.dart';
import '../../core/api/endpoints.dart';
import '../../models/common/property_info_model.dart';
import '../../models/inventory/request_detail_model.dart';
import '../../models/inventory/stock_location_model.dart';

class RequestModifyScreen extends StatefulWidget {
  const RequestModifyScreen({super.key});

  @override
  State<RequestModifyScreen> createState() => _RequestModifyScreenState();
}

class _RequestModifyScreenState extends State<RequestModifyScreen> {
  final ctrl = RequestModifyController();
  final issueCtrl = IssueController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';
  PropertyInfo? propertyInfo;
  DateTime selectedDate = DateTime.now();
  final dateCtrl = TextEditingController();

  int? requestId;
  String? selectedRequestNo;
  StockLocationdata? selectedDepartment;

  List items = [];
  bool isLoading = false;

  bool get _isClosed => (ctrl.requestDetails['status'] ?? '').toString().toUpperCase() == 'CLOSED';

  @override
  void initState() {
    super.initState();
    dateCtrl.text = DateFormat('dd-MMM-yyyy').format(selectedDate);
    _initLoad();
    _loadPropertyInfo();
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });
    setState(() {
      propertyInfo = propertyCtrl.data;
    });
  }

  Future<void> _initLoad() async {
    setState(() => isLoading = true);
    await issueCtrl.getdepartment();
    await _loadRequests();
    setState(() => isLoading = false);
  }

  Future<void> _loadRequests() async {
    final date = DateFormat('yyyy-MM-dd').format(selectedDate);
    setState(() => isLoading = true);
    await ctrl.loadRequestsByDate(date);
    setState(() {
      isLoading = false;
      if (requestId != null && !ctrl.requests.any((e) => e['id'] == requestId)) {
        requestId = null;
        selectedRequestNo = null;
        items = [];
        selectedDepartment = null;
      }
    });
  }

  Future<void> _loadDetails(int id, String reqNo) async {
    setState(() {
      requestId = id;
      selectedRequestNo = reqNo;
      isLoading = true;
    });

    await ctrl.loadRequestDetails(id);

    items = List.from(ctrl.items);

    final deptId = ctrl.requestDetails['department'];

    try {
      selectedDepartment = issueCtrl.departments.firstWhere(
        (e) => e.locationName.toString() == deptId.toString(),
      );
    } catch (e) {
      selectedDepartment = null;
    }

    setState(() => isLoading = false);
  }

  double get total {
    double t = 0;
    for (var i in items) {
      t += double.parse(i['qty'].toString()) *
          double.parse(i['rate'].toString());
    }
    return t;
  }

  double get taxTotal => items.fold<double>(0, (sum, item) {
        final amount = (double.tryParse(item['qty'].toString()) ?? 0) *
            (double.tryParse(item['rate'].toString()) ?? 0);
        final tax = double.tryParse(item['tax']?.toString() ?? '') ?? 0;
        return sum + amount * tax / 100;
      });
  double get grandTotal => total + taxTotal;

  Future<void> _save() async {
    if (requestId == null) {
      _msg("Please select a request first");
      return;
    }

    if (items.isEmpty) {
      _msg("At least one item required");
      return;
    }

    await ctrl.modifyRequest(
      requestId: requestId!,
      department: selectedDepartment?.locationName.toString() ?? '',
      items: items,
    );

    _msg("Request Updated Successfully");
    await _loadRequests();
    if (requestId != null) {
      await _loadDetails(requestId!, selectedRequestNo ?? '');
    }
  }

  void _msg(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m)),
    );
  }

  void _reprint() {
    if (requestId == null) {
      _msg("Select request");
      return;
    }
    reprintRequest(requestId!);
  }

  Future<void> _cancelRequest() async {
    if (requestId == null) {
      _msg("Select request");
      return;
    }

    final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cancel Request'),
            content: const Text(
              'Cancel this request? It is allowed only if no item is issued.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('No'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Yes, Cancel'),
              ),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    await ApiClient.put('${ApiEndpoints.requests}/$requestId/cancel', {});
    _msg("Request cancelled");
    await _loadRequests();
    setState(() {
      requestId = null;
      selectedRequestNo = null;
      items = [];
      selectedDepartment = null;
    });
  }

  Future<void> reprintRequest(int id) async {
    final res = await ApiClient.get('${ApiEndpoints.requests}/$id');
    final request = RequestDetail.fromJson(res['data']);
    await _printRequest(request);
  }

  Future<void> _printRequest(RequestDetail request) async {
    final pdf = pw.Document();
    final property = propertyCtrl.data;
    final subTotal = request.items.fold<double>(0, (sum, i) => sum + i.amount);
    final totalTax = request.items.fold<double>(0, (sum, i) => sum + i.taxAmount);
    final grandTotal = subTotal + totalTax;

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
                    pw.Text(property?.address ?? ''),
                    pw.Text("GSTIN: ${property?.gstNo ?? ''}"),
                    if ((property?.email ?? '').isNotEmpty)
                      pw.Text("Email: ${property?.email}"),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Text(
                  "PURCHASE REQUISITION",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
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
                  pw.Text("Requisition No: ${request.requestNo}"),
                  pw.Text("Department: ${request.department}"),
                  pw.Text("Created By: ${request.createdBy}"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    "Date: ${DateFormat('dd-MM-yyyy').format(request.requestDate)}",
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(),
            columnWidths: const {
              0: pw.FixedColumnWidth(30),
              1: pw.FixedColumnWidth(60),
              2: pw.FlexColumnWidth(3),
              3: pw.FixedColumnWidth(40),
              4: pw.FixedColumnWidth(50),
              5: pw.FixedColumnWidth(60),
              6: pw.FixedColumnWidth(60),
              7: pw.FixedColumnWidth(45),
              8: pw.FixedColumnWidth(75),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _cell("S.No", bold: true),
                  _cell("Code", bold: true),
                  _cell("Item Description", bold: true),
                  _cell("Brand", bold: true),
                  _cell("Unit", bold: true),
                  _cell("Qty", bold: true),
                  _cell("Rate", bold: true),
                  _cell("Tax %", bold: true),
                  _cell("Amount (Incl. Tax)", bold: true),
                ],
              ),
              ...List.generate(request.items.length, (i) {
                final item = request.items[i];
                final amount = item.netAmount;

                return pw.TableRow(
                  children: [
                    _cell("${i + 1}"),
                    _cell(item.itemId.toString()),
                    _cell(item.name),
                    _cell(item.brand),
                    _cell(item.unit),
                    _cell(item.qty.toStringAsFixed(2)),
                    _cell(item.rate.toStringAsFixed(2)),
                    _cell('${item.tax}%'),
                    _cell(amount.toStringAsFixed(2)),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 15),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.SizedBox(
                width: 200,
                child: pw.Column(
                  children: [
                    _totalRow("Sub Total", subTotal),
                    _totalRow("Tax Total", totalTax),
                    pw.Divider(),
                    _totalRow("Net Amount", grandTotal, bold: true),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 40),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(children: [
                pw.Text("Prepared By"),
                pw.SizedBox(height: 30),
              ]),
              pw.Column(children: [
                pw.Text("Store Incharge"),
                pw.SizedBox(height: 30),
              ]),
              pw.Column(children: [
                pw.Text("Approved By"),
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

  pw.Widget _totalRow(String label, double value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value.toStringAsFixed(2), style: style),
      ],
    );
  }

  // ================= UI BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Modify Request"),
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
      title: 'Search Requests',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _dateField(),
          FilledButton.icon(
            icon: const Icon(Icons.search),
            onPressed: _loadRequests,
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
                onChanged: _isClosed ? null : (v) {
                  setState(() {
                    selectedDepartment = v;
                  });
                },
              ),
            ),
          _amountChip('Requests Found', ctrl.requests.length.toDouble()),
          if (requestId != null) _amountChip('Total Amount', total),
        ],
      ),
    );
  }

  // ================= DOCUMENTS CARD (LEFT) =================
  Widget _documentsCard() {
    return _card(
      title: 'Documents (${ctrl.requests.length})',
      isExpanded: true,
      child: ctrl.requests.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No requests found for this date',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          : ListView.separated(
              itemCount: ctrl.requests.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final req = ctrl.requests[index];
                final id = int.tryParse(req['id'].toString()) ?? 0;
                final isSelected = requestId == id;
                final creator = req['creator']?['full_name'] ??
                    req['creator']?['username'] ?? 'Unknown';

                return InkWell(
                  onTap: () => _loadDetails(id, req['request_no'] ?? ''),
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
                          isSelected ? Icons.check_circle : Icons.assignment_outlined,
                          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade600,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                req['request_no'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Dept: ${req['department'] ?? 'General'}",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                              Text(
                                "Created by: $creator",
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                overflow: TextOverflow.ellipsis,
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
      title: requestId != null
          ? 'Items for $selectedRequestNo (${items.length})'
          : 'Document Items',
      isExpanded: true,
      child: requestId == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app_outlined, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    "Select a request from the left list to view and edit items",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          : items.isEmpty
              ? const Center(
                  child: Text("No items in this request", style: TextStyle(color: Colors.grey)),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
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
                        final itemName = item['item_master'] != null
                            ? item['item_master']['item_name']
                            : (item['item_name'] ?? '');
                        final brand = item['item_master'] != null
                            ? (item['item_master']['brand'] ?? '')
                            : (item['brand'] ?? '');
                        final unit = item['item_master'] != null
                            ? item['item_master']['unit']
                            : (item['unit'] ?? '');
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
                                    enabled: !_isClosed,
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
                                    enabled: !_isClosed,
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
                            DataCell(
                              Text(tax.toStringAsFixed(2)),
                            ),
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
                                onPressed: _isClosed ? null : () {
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
                    ),
                  ),
                ),
    );
  }

  // ================= FOOTER =================
  Widget _footer() {
    return Row(
      children: [
        if (requestId != null) ...[
          _amountChip('Subtotal', total),
          _amountChip('Tax', taxTotal),
          _amountChip('Total', grandTotal),
        ],
        const Spacer(),
        if (requestId != null) ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.cancel_outlined, color: Colors.red),
            label: const Text('Cancel Request', style: TextStyle(color: Colors.red)),
            onPressed: _isClosed ? null : _cancelRequest,
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text('Reprint'),
            onPressed: _reprint,
          ),
        ],
        FilledButton.icon(
          icon: const Icon(Icons.save),
          label: const Text('Save Changes'),
          onPressed: requestId == null || _isClosed ? null : _save,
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
              await _loadRequests();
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
