import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/supplier_controller.dart';
import '../../controllers/purchase/purchase_order_modify_controller.dart';
import '../../controllers/settings/property_info_controller.dart'
    show PropertyInfoController;
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/common/property_info_model.dart';
import '../../models/inventory/purchase_order_model.dart';
import '../../models/inventory/supplier_model.dart';

class PurchaseOrderModifyScreen extends StatefulWidget {
  const PurchaseOrderModifyScreen({super.key});

  @override
  State<PurchaseOrderModifyScreen> createState() =>
      _PurchaseOrderModifyScreenState();
}

class _PurchaseOrderModifyScreenState extends State<PurchaseOrderModifyScreen> {
  final ctrl = PurchaseOrderModifyController();
  final supplierCtrl = SupplierController();
  final propertyCtrl = PropertyInfoController();
  PropertyInfo? propertyInfo;
  DateTime selectedDate = DateTime.now();
  int? selectedPoId;
  int? supplierId;

  List items = [];

  @override
  void initState() {
    super.initState();
    _loadPOs();
    _loadPropertyInfo();
    supplierCtrl.load();
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
    setState(() {
      propertyInfo = propertyCtrl.data;
    });
  }

  Future<void> _loadPOs() async {
    final date = DateFormat('yyyy-MM-dd').format(selectedDate);
    await ctrl.loadPOByDate(date);
    setState(() {});
  }

  Future<void> _loadDetails(int id) async {
    await ctrl.loadPODetails(id);

    supplierId = ctrl.poDetails['supplier_id'];
    items = List.from(ctrl.items);

    setState(() {});
  }

  double get total {
    double t = 0;
    for (var i in items) {
      t += (double.parse(i['qty'].toString()) *
          double.parse(i['rate'].toString()));
    }
    return t;
  }

  Future<void> _save() async {
    if (selectedPoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select Purchase Order")),
      );
      return;
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("At least 1 item is required")),
      );
      return;
    }

    await ctrl.modifyPO(
      poId: selectedPoId!,
      supplierId: supplierId!,
      items: items,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Purchase Order Updated")),
    );
  }

  Future<void> _cancelPO() async {
    if (selectedPoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select Purchase Order")),
      );
      return;
    }

    final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cancel Purchase Order'),
            content: const Text(
              'Cancel this PO? It is allowed only if no item is received.',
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

    await ApiClient.post(
      '${ApiEndpoints.purchaseOrders}/$selectedPoId/cancel',
      {},
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Purchase Order cancelled")),
    );

    await _loadPOs();
    setState(() {
      selectedPoId = null;
      supplierId = null;
      items = [];
    });
  }

  void _reprint() {
    if (selectedPoId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Select PO first")));
      return;
    }

    reprintPO(selectedPoId!);
  }

  Future<void> reprintPO(int poId) async {
    final res = await ApiClient.get(
      '${ApiEndpoints.purchaseOrders}/$poId/print',
    );

    if (res['success'] != true) {
      throw Exception("Failed to fetch PO");
    }

    final po = PurchaseOrder.fromJson(res['data']);

    await _printPurchaseOrder(po);
  }

  Future<void> _printPurchaseOrder(PurchaseOrder po) async {
    final pdf = pw.Document();

    final supplier = supplierCtrl.list.firstWhere((e) => e.id == po.supplierId);

    final subTotal =
        po.items.fold<double>(0, (sum, item) => sum + (item.qty * item.rate));

    final grandTotal = subTotal;

    final property = propertyInfo;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          /// ================= HEADER =================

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
                    pw.Text("${property?.address}"),
                    pw.Text("Mobile: ${property?.mobile}"),
                    pw.Text("Email: ${property?.email}"),
                    pw.Text("GSTIN: ${property?.gstNo}"),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                ),
                child: pw.Text(
                  "PURCHASE ORDER",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              "REPRINT",
              style: pw.TextStyle(
                color: PdfColors.red,
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.SizedBox(height: 20),

          /// ================= SUPPLIER & PO INFO =================
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("To,",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text(supplier.supplierName),
                  pw.Text(supplier.address ?? ""),
                  pw.Text("GSTIN: ${supplier.taxIdNumber ?? ""}"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("PO No: ${po.poNo}"),
                  pw.Text(
                      "Date: ${DateFormat('dd-MMM-yyyy').format(po.poDate)}"),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= ITEM TABLE =================
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(30),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(1),
              4: const pw.FlexColumnWidth(1),
              5: const pw.FlexColumnWidth(1),
              6: const pw.FlexColumnWidth(1),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _tableCell("S.No", bold: true),
                  _tableCell("Item"),
                  _tableCell("Brand"),
                  _tableCell("Unit"),
                  _tableCell("Qty"),
                  _tableCell("Rate"),
                  _tableCell("Amount"),
                ],
              ),
              ...List.generate(po.items.length, (i) {
                final item = po.items[i];
                return pw.TableRow(
                  children: [
                    _tableCell("${i + 1}"),
                    _tableCell(item.itemName),
                    _tableCell(item.brand),
                    _tableCell(item.unit),
                    _tableCell(item.qty.toString()),
                    _tableCell(item.rate.toStringAsFixed(2)),
                    _tableCell(item.amount.toStringAsFixed(2)),
                  ],
                );
              }),
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= TOTAL SECTION =================
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 250,
              child: pw.Column(
                children: [
                  _totalRow("Sub Total", subTotal),
                  //  _totalRow("GST", totalGST),
                  pw.Divider(),
                  _totalRow("Grand Total", grandTotal, bold: true),
                ],
              ),
            ),
          ),

          pw.SizedBox(height: 30),

          /// ================= FOOTER =================
          pw.Text(
            "Thank you for your business. Please supply the above items as per agreed terms.",
          ),

          pw.SizedBox(height: 40),

          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                children: [
                  pw.Text("Authorized Signature"),
                  pw.SizedBox(height: 30),
                  pw.Text(property!.legalName,
                      style: const pw.TextStyle(fontSize: 7)),
                ],
              ),
              pw.Column(
                children: [
                  pw.Text("Supplier Signature"),
                  pw.SizedBox(height: 30),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  pw.Widget _tableCell(String text, {bool bold = false}) {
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
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text(value.toStringAsFixed(2),
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FB),
      appBar: AppBar(
        elevation: 0,
        title: const Text("Modify Purchase Order"),
        actions: [
          TextButton.icon(
            onPressed: _cancelPO,
            icon: const Icon(Icons.cancel_outlined),
            label: const Text("Cancel PO"),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: _reprint,
            icon: const Icon(Icons.print),
            label: const Text("Reprint"),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text("Update PO"),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// SECTION TITLE
            const Text(
              "Purchase Order Details",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 16),

            /// ================= FILTER BAR =================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  /// DATE
                  SizedBox(
                    width: 220,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        DateFormat('dd-MMM-yyyy').format(selectedDate),
                      ),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );

                        if (d != null) {
                          selectedDate = d;
                          await _loadPOs();
                        }
                      },
                    ),
                  ),

                  const SizedBox(width: 16),

                  /// PO
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: "Purchase Order",
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: ctrl.purchaseOrders
                          .map((e) => DropdownMenuItem<int>(
                                value: e['id'],
                                child: Text(e['po_no']),
                              ))
                          .toList(),
                      onChanged: (v) {
                        selectedPoId = v;
                        if (v != null) _loadDetails(v);
                      },
                    ),
                  ),

                  const SizedBox(width: 16),

                  /// SUPPLIER
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: supplierId,
                      decoration: const InputDecoration(
                        labelText: "Supplier",
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: supplierCtrl.list
                          .map((Supplier s) => DropdownMenuItem(
                                value: s.id,
                                child: Text(s.supplierName),
                              ))
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          supplierId = v;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// ================= GRID TITLE =================
            const Text(
              "Items",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            /// ================= MODERN GRID =================
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor:
                        WidgetStateProperty.all(Colors.grey.shade100),
                    columnSpacing: 40,
                    columns: const [
                      DataColumn(label: Text("S.No")),
                      DataColumn(label: Text("Item")),
                      DataColumn(label: Text("Qty")),
                      DataColumn(label: Text("Rate")),
                      DataColumn(label: Text("Amount")),
                      DataColumn(label: Text("")),
                    ],
                    rows: List.generate(items.length, (i) {
                      final item = items[i];

                      final amount = (double.parse(item['qty'].toString()) *
                          double.parse(item['rate'].toString()));

                      return DataRow(
                        color: WidgetStateProperty.resolveWith((states) {
                          if (i.isEven) {
                            return const Color(0xffFAFBFD);
                          }
                          return Colors.white;
                        }),
                        cells: [
                          DataCell(Text("${i + 1}")),
                          DataCell(Text(item['item_name'])),
                          DataCell(
                            SizedBox(
                              width: 80,
                              child: TextFormField(
                                initialValue: item['qty'].toString(),
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                onChanged: (v) {
                                  item['qty'] = double.tryParse(v) ?? 0;
                                  setState(() {});
                                },
                              ),
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 90,
                              child: TextFormField(
                                initialValue: item['rate'].toString(),
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                onChanged: (v) {
                                  item['rate'] = double.tryParse(v) ?? 0;
                                  setState(() {});
                                },
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              amount.toStringAsFixed(2),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          DataCell(
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              color: Colors.red,
                              onPressed: () {
                                items.removeAt(i);
                                setState(() {});
                              },
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// ================= TOTAL BAR =================
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Text(
                    "Total Amount",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "₹ ${total.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
