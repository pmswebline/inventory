import '../../core/auth/token_storage.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/issue_controller.dart' show IssueController;
import '../../controllers/inventory/item_controller.dart';
import '../../controllers/inventory/numbering_settings_controller.dart';
import '../../controllers/inventory/supplier_controller.dart';
import '../../controllers/purchase/purchase_order_controller.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../models/common/property_info_model.dart';
import '../../models/inventory/item_model.dart';
import '../../models/inventory/purchase_item_model.dart';
import '../../models/inventory/purchase_order_model.dart';
import '../../models/inventory/stock_location_model.dart';
import '../../utils/date_picker_helper.dart';
import '../../widgets/scrollable_data_table.dart';

class PurchaseOrderScreen extends StatefulWidget {
  const PurchaseOrderScreen({super.key});

  @override
  State<PurchaseOrderScreen> createState() => _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState extends State<PurchaseOrderScreen> {
  // ================= HEADER =================
  final _poNo = TextEditingController(text: '3');
  DateTime _date = DateTime.now();
  int? _supplierId;

  String? _selectedItemName;
  int? _selectedBrandItemId;
  List<Item> _filteredBrands = [];

  // ================= ITEM =================
  final _code = TextEditingController();
  final numberingCtrl = NumberingSettingsController();
  final _unit = TextEditingController(text: 'PCS');
  final _qty = TextEditingController();
  final _rate = TextEditingController();
  final _tax = TextEditingController();
  final depctrl = IssueController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';
  PropertyInfo? propertyInfo;

  int? _editIndex;
  final List<PurchaseItem> _items = [];
  StockLocationdata? _selectedDepartment;
  bool _isStockable = true;
  final supplierCtrl = SupplierController();
  final itemCtrl = ItemController();
  final poCtrl = PurchaseOrderController();

  // NEW: State variable to prevent double-submits
  bool _isSaving = false;

  // NEW: ================= FOCUS NODES =================
  final FocusNode _supplierFocus = FocusNode();
  final FocusNode _dateFocus = FocusNode();
  final FocusNode _itemCodeFocus = FocusNode();
  final FocusNode _itemNameFocus = FocusNode();
  final FocusNode _brandFocus = FocusNode();
  final FocusNode _qtyFocus = FocusNode();
  final FocusNode _rateFocus = FocusNode();
  final FocusNode _taxFocus = FocusNode();
  final FocusNode _departmentFocus = FocusNode();
  final FocusNode _addBtnFocus = FocusNode();
  final FocusNode _saveBtnFocus = FocusNode();

  // NEW: GlobalKeys to control the DropdownSearch widgets programmatically
  final GlobalKey<DropdownSearchState<int>> _supplierSearchKey =
      GlobalKey<DropdownSearchState<int>>();
  final GlobalKey<DropdownSearchState<String>> _itemSearchKey =
      GlobalKey<DropdownSearchState<String>>();

  // ================= TOTAL =================
  double get totalAmount => _items.fold(0, (s, e) => s + e.amount);
  double get totalGST => _items.fold(0, (s, e) => s + e.taxAmount);
  double get grandTotal => totalAmount + totalGST;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _loadPropertyInfo();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });

    // NEW: Auto-focus the first field (Supplier) when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _supplierFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    // NEW: Dispose all nodes
    _supplierFocus.dispose();
    _dateFocus.dispose();
    _itemCodeFocus.dispose();
    _itemNameFocus.dispose();
    _brandFocus.dispose();
    _qtyFocus.dispose();
    _rateFocus.dispose();
    _taxFocus.dispose();
    _departmentFocus.dispose();
    _addBtnFocus.dispose();
    _saveBtnFocus.dispose();
    super.dispose();
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
    setState(() {
      propertyInfo = propertyCtrl.data;
    });
  }

  Future<void> _loadInitialData() async {
    await supplierCtrl.load();
    await itemCtrl.load();
    await depctrl.getdepartment();
    final no = await numberingCtrl.getNextPoNo(_date);
    setState(() {
      _poNo.text = no;
    });
  }

  // ================= ADD / UPDATE ITEM =================
  Future<void> _saveItem() async {
    if (_qty.text.isEmpty) return;

    final qty = double.tryParse(_qty.text) ?? 0;

    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid quantity')),
      );
      return;
    }

    if (_selectedBrandItemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Brand is required')),
      );
      return;
    }

    final alreadyExists = _items.any((e) =>
        int.parse(e.itemId.toString()) ==
            int.parse(_selectedBrandItemId.toString()) &&
        _editIndex == null);

    if (alreadyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Item already added. Please modify or delete existing item.')),
      );
      return;
    }

    if (!_isStockable && _selectedDepartment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Department is required')),
      );
      return;
    }

    final item = PurchaseItem(
      itemCode: _code.text,
      itemName: _selectedItemName!,
      brand:
          _filteredBrands.firstWhere((e) => e.id == _selectedBrandItemId).brand,
      unit: _unit.text,
      qty: double.parse(_qty.text),
      rate: double.parse(_rate.text),
      tax: int.parse(_tax.text.isEmpty ? "0" : _tax.text),
      itemId: int.parse(_selectedBrandItemId.toString()),
      department: !_isStockable ? _selectedDepartment!.id.toString() : "",
    );

    setState(() {
      if (_editIndex == null) {
        _items.add(item);
      } else {
        _items[_editIndex!] = item;
        _editIndex = null;
      }
    });

    // NEW: "Add More" Loop dialog logic
    final addMore = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Item Added"),
        content: const Text("Do you want to add more items?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Add More"),
          ),
        ],
      ),
    );

    if (addMore == true) {
      _clearItem();
      _itemCodeFocus.requestFocus(); // Back to start of loop
    } else {
      _clearItem();
      _saveBtnFocus.requestFocus(); // Straight to save button
    }
  }

  void _editItem(int i) {
    final r = _items[i];
    _editIndex = i;
    _code.text = r.itemCode;
    _selectedItemName = r.itemName;
    _filteredBrands =
        itemCtrl.list.where((e) => e.itemName == r.itemName).toList();
    _selectedBrandItemId = r.itemId;
    _unit.text = r.unit;
    _qty.text = r.qty.toString();
    _rate.text = r.rate.toString();
    _isStockable = r.department.isEmpty;
    final deptId = int.tryParse(r.department ?? "");
    if (deptId != null) {
      final dept = depctrl.departments
          .where((e) => e.id == deptId)
          .cast<StockLocationdata?>()
          .firstOrNull;
      if (dept != null) {
        _selectedDepartment = dept;
      }
    }
    setState(() {});

    // NEW: Jump to itemName after pressing edit
    _itemNameFocus.requestFocus();
  }

  void _deleteItem(int i) {
    setState(() => _items.removeAt(i));
  }

  void _clearItem() {
    _code.clear();
    _qty.clear();
    _rate.clear();
    _tax.clear();
    _selectedItemName = null;
    _isStockable = true;
    _selectedDepartment = null;
    setState(() {});
  }

  Future<void> _finalclearItem() async {
    final no = await numberingCtrl.getNextPoNo(_date);
    setState(() {
      _selectedBrandItemId = null;
      _selectedItemName = null;
      _supplierId = null;

      _code.clear();
      _qty.clear();
      _rate.clear();
      _tax.clear();
      _unit.clear();
      _editIndex = null;
      _items.clear();

      _poNo.text = no;
    });
  }

  Future<void> _savePurchaseOrder() async {
    // NEW: Double-Submit Prevention
    if (_isSaving) return;

    if (_supplierId == null) {
      _showMessage("Select supplier");
      return;
    }

    if (_items.isEmpty) {
      _showMessage("Add at least one item");
      return;
    }

    // NEW: Instantly throw focus away to prevent button mashing
    _itemNameFocus.requestFocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final po = PurchaseOrder(
        poNo: _poNo.text,
        manualNo: "",
        supplierId: int.parse(_supplierId.toString()),
        poDate: _date,
        items: _items.map((e) {
          return PurchaseItem(
              itemId: e.itemId,
              itemCode: e.itemCode,
              itemName: e.itemName,
              brand: e.brand,
              unit: e.unit,
              qty: e.qty,
              rate: e.rate,
              department: e.department,
              tax: e.tax);
        }).toList(),
      );

      await poCtrl.create(po);

      final shouldPrint = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Print Purchase Order"),
          content: const Text("Do you want to print this Purchase Order?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("No"),
            ),
            FilledButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Yes"),
            ),
          ],
        ),
      );

      if (shouldPrint == true) {
        await _printPurchaseOrder();
      }

      _showMessage("Purchase Order Saved");
      _finalclearItem();
      _itemCodeFocus
          .requestFocus(); // Focus back to item code for a brand new request
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Purchase Order'),
        centerTitle: true,
      ),
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _headerCard(),
              const SizedBox(height: 12),
              _itemEntryCard(),
              const SizedBox(height: 12),
              Expanded(child: _itemsTableCard()),
              const SizedBox(height: 12),
              _footerCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _headerCard() {
    return _card(
      title: 'Purchase Order Information',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _field(_poNo, 'PO No', readOnly: true),
          SizedBox(
            width: 260,
            // UPDATED: Wrapped Supplier DropdownSearch to handle Enter key
            child: Focus(
              focusNode: _supplierFocus,
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent &&
                    (event.logicalKey == LogicalKeyboardKey.enter ||
                        event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
                  _supplierSearchKey.currentState?.openDropDownSearch();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: DropdownSearch<int>(
                key: _supplierSearchKey,
                selectedItem: _supplierId,
                items: (filter, infiniteScrollProps) =>
                    supplierCtrl.list.map((s) => s.id).toList(),
                itemAsString: (id) {
                  final supplier =
                      supplierCtrl.list.firstWhere((e) => e.id == id);
                  return supplier.supplierName;
                },
                popupProps: const PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: TextFieldProps(
                    decoration: InputDecoration(
                      hintText: "Search supplier...",
                    ),
                  ),
                ),
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "Supplier",
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _supplierId = value;
                  });
                  _dateFocus.requestFocus(); // Move to Date
                },
              ),
            ),
          ),
          _dateField(),
        ],
      ),
    );
  }

  // ================= ITEM ENTRY =================
  Widget _itemEntryCard() {
    return _card(
      title: 'Item Entry',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          // UPDATED: Catch Enter on Item Code
          SizedBox(
            width: 220, // matching your _field width
            child: Focus(
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent &&
                    (event.logicalKey == LogicalKeyboardKey.enter ||
                        event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
                  _itemNameFocus.requestFocus();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: TextField(
                focusNode: _itemCodeFocus,
                controller: _code,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Item Code'),
              ),
            ),
          ),
          SizedBox(
            width: 260,
            // UPDATED: Item Name handles Enter to open, Left arrow to go back
            child: Focus(
              focusNode: _itemNameFocus,
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
                      event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    _itemCodeFocus.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.enter ||
                      event.logicalKey == LogicalKeyboardKey.numpadEnter) {
                    _itemSearchKey.currentState?.openDropDownSearch();
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: DropdownSearch<String>(
                key: _itemSearchKey,
                selectedItem: _selectedItemName,
                items: (filter, infiniteScrollProps) =>
                    itemCtrl.list.map((e) => e.itemName).toSet().toList(),
                popupProps: const PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: TextFieldProps(
                    decoration: InputDecoration(
                      hintText: "Search item...",
                    ),
                  ),
                ),
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "Item Name",
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedItemName = value;
                    _filteredBrands = itemCtrl.list
                        .where((e) => e.itemName == value)
                        .toList();
                    _selectedBrandItemId = null;
                    _code.clear();
                    _rate.clear();
                    _qty.clear();
                  });
                  _brandFocus.requestFocus();
                },
              ),
            ),
          ),

          SizedBox(
            width: 220,
            // UPDATED: Brand handles left arrow
            child: Focus(
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                  _itemNameFocus.requestFocus();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: DropdownButtonFormField<int>(
                focusNode: _brandFocus,
                initialValue: _selectedBrandItemId,
                items: _filteredBrands
                    .map((e) => DropdownMenuItem(
                          value: e.id,
                          child: Text(e.brand),
                        ))
                    .toList(),
                onChanged: (v) {
                  final selected = _filteredBrands.firstWhere((e) => e.id == v);
                  setState(() {
                    _selectedBrandItemId = v;
                    _code.text = selected.itemCode;
                    _unit.text = selected.unit;
                    _rate.text = selected.rate.toString();
                    _isStockable = selected.stockable;
                    _tax.text = selected.tax.toString();
                    if (_isStockable) {
                      _selectedDepartment = null;
                    }
                  });
                  _qtyFocus.requestFocus();
                },
                decoration: const InputDecoration(labelText: 'Brand'),
              ),
            ),
          ),
          _field(_unit, 'Unit', readOnly: true),

          // UPDATED: Numbers using the new dynamic _number method for arrows
          _number(_qty, 'Qty',
              focusNode: _qtyFocus,
              prevNode: _brandFocus,
              onSubmit: () => _rateFocus.requestFocus()),
          _number(_rate, 'Rate',
              focusNode: _rateFocus,
              prevNode: _qtyFocus,
              onSubmit: () => _taxFocus.requestFocus()),
          _number(_tax, 'Tax %', focusNode: _taxFocus, prevNode: _rateFocus,
              onSubmit: () {
            // Dynamic next step: If needs department, go there. Else add item!
            if (!_isStockable) {
              _departmentFocus.requestFocus();
            } else {
              _addBtnFocus.requestFocus();
            }
          }),

          if (!_isStockable)
            SizedBox(
              width: 260,
              // UPDATED: Department handles Left Arrow to jump back to Tax
              child: Focus(
                onKeyEvent: (node, event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    _taxFocus.requestFocus();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: DropdownButtonFormField<StockLocationdata>(
                  focusNode: _departmentFocus,
                  initialValue: _selectedDepartment,
                  decoration: const InputDecoration(labelText: 'Department'),
                  items: depctrl.departments.map((d) {
                    return DropdownMenuItem(
                      value: d,
                      child: Text(d.locationName),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedDepartment = val;
                    });
                    _addBtnFocus.requestFocus();
                  },
                ),
              ),
            ),

          FilledButton.icon(
            focusNode: _addBtnFocus,
            icon: const Icon(Icons.add),
            label: Text(_editIndex == null ? 'Add Item' : 'Update Item'),
            onPressed: _saveItem,
          ),
        ],
      ),
    );
  }

  // ================= TABLE =================
  Widget _itemsTableCard() {
    return LayoutBuilder(builder: (context, constraints) {
      return SizedBox(
          height: constraints.maxHeight,
          child: ScrollableDataTable(child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                columns: const [
                  DataColumn(label: Text('S.No')),
                  DataColumn(label: Text('Item Code')),
                  DataColumn(label: Text('Item Name')),
                  DataColumn(label: Text('Brand')),
                  DataColumn(label: Text('Unit')),
                  DataColumn(label: Text('Qty')),
                  DataColumn(label: Text('Rate')),
                  DataColumn(label: Text('Tax %')),
                  DataColumn(label: Text('Amount (Incl. GST)')),
                  DataColumn(label: Text('Department')),
                  DataColumn(label: Text('Action')),
                ],
                rows: List.generate(_items.length, (i) {
                  final r = _items[i];
                  String depname = "";
                  final deptId = int.tryParse(r.department ?? "");
                  if (deptId != null) {
                    final dept = depctrl.departments
                        .where((e) => e.id == deptId)
                        .cast<StockLocationdata?>()
                        .firstOrNull;

                    if (dept != null) {
                      depname = dept.locationName;
                    }
                  }

                  return DataRow(
                    color: WidgetStateProperty.all(
                        i.isEven ? Colors.grey.shade50 : Colors.white),
                    cells: [
                      DataCell(Text('${i + 1}')),
                      DataCell(Text(r.itemCode)),
                      DataCell(Text(r.itemName)),
                      DataCell(Text(r.brand)),
                      DataCell(Text(r.unit)),
                      DataCell(Text(r.qty.toString())),
                      DataCell(Text(r.rate.toStringAsFixed(2))),
                      DataCell(Text(r.tax.toStringAsFixed(0))),
                      DataCell(Text(r.netAmount.toStringAsFixed(2))),
                      DataCell(Text(depname)),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editItem(i),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteItem(i),
                          ),
                        ],
                      )),
                    ],
                  );
                }),
              )));
    });
  }

  // ================= FOOTER =================
  Widget _footerCard() {
    return _card(
      child: Row(
        children: [
          Chip(
            label: Text(
              'Subtotal: ${totalAmount.toStringAsFixed(2)}   '
              'Tax: ${totalGST.toStringAsFixed(2)}   '
              'Total: ${grandTotal.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Spacer(),
          // UPDATED: Save button handles Double-Submit lock and displays a loader
          FilledButton.icon(
            focusNode: _saveBtnFocus,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.save),
            label: Text(_isSaving ? 'Saving...' : 'Save'),
            onPressed: _isSaving ? null : _savePurchaseOrder,
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  // ================= COMMON =================
  Widget _card({String? title, required Widget child}) => Material(
        color: Colors.white,
        elevation: 1,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(),
              ],
              child,
            ],
          ),
        ),
      );

  // UPDATED: Now optionally accepts a focus node
  Widget _field(TextEditingController c, String l,
          {bool readOnly = false, FocusNode? focusNode}) =>
      SizedBox(
        width: 220,
        child: TextField(
          focusNode: focusNode,
          controller: c,
          readOnly: readOnly,
          textInputAction: TextInputAction.next,
          onEditingComplete: _nextFocus,
          decoration: InputDecoration(labelText: l),
        ),
      );

  // UPDATED: Rebuilt to handle custom callbacks for Enter and Up Arrow
  Widget _number(TextEditingController c, String l,
          {FocusNode? focusNode,
          FocusNode? prevNode,
          VoidCallback? onSubmit}) =>
      SizedBox(
        width: 140,
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.arrowUp) {
              prevNode?.requestFocus();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: TextField(
            focusNode: focusNode,
            controller: c,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) {
              if (onSubmit != null) onSubmit();
            },
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d*\.?\d{0,2}'),
              ),
            ],
            decoration: InputDecoration(labelText: l),
          ),
        ),
      );

  void _nextFocus() {
    FocusScope.of(context).nextFocus();
  }

  Future<pw.MemoryImage?> _loadLogoFromUrl(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        Uint8List bytes = response.bodyBytes;
        return pw.MemoryImage(bytes);
      }
    } catch (e) {
      debugPrint("Logo load error: $e");
    }

    return null;
  }

  Future<void> _printPurchaseOrder() async {
    await supplierCtrl.load();
    final pdf = pw.Document();
    final supplier = supplierCtrl.list.firstWhere((e) => e.id == _supplierId);

    final gst = totalGST;
    final totalWithTax = grandTotal;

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
                  pw.Text("Supplier: ${supplier.supplierName}"),
                  pw.Text(supplier.address ?? ""),
                  pw.Text("GSTIN: ${supplier.taxIdNumber ?? ""}"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("PO No: ${_poNo.text}"),
                  pw.Text("Date: ${DateFormat('dd-MMM-yyyy').format(_date)}"),
                  pw.Text("Created By: $_currentUserName"),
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
              7: const pw.FlexColumnWidth(1),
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
                  _tableCell("GST %"),
                    _tableCell("Amount (Incl. GST)"),
                ],
              ),
              ...List.generate(_items.length, (i) {
                final item = _items[i];
                return pw.TableRow(
                  children: [
                    _tableCell("${i + 1}"),
                    _tableCell(item.itemName),
                    _tableCell(item.brand),
                    _tableCell(item.unit),
                    _tableCell(item.qty.toString()),
                    _tableCell(item.rate.toStringAsFixed(2)),
                    _tableCell("${item.tax}%"),
                    _tableCell(item.netAmount.toStringAsFixed(2)),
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
                  _totalRow("Sub Total", totalAmount),
                  _totalRow("GST", gst),
                  pw.Divider(),
                  _totalRow("Grand Total", totalWithTax, bold: true),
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

  Widget _dropdown(
    String label,
    List<String> data,
    String? value,
    ValueChanged<String?> onChanged,
  ) =>
      SizedBox(
        width: 260,
        child: DropdownButtonFormField<String>(
          initialValue: value,
          items: data
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(labelText: label),
        ),
      );

  Widget _dateField() {
    return SizedBox(
      width: 180,
      child: TextField(
        focusNode: _dateFocus, // UPDATED: Focus node assigned here
        readOnly: true,
        controller: TextEditingController(
          text: DateFormat('dd-MMM-yyyy').format(_date),
        ),
        decoration: const InputDecoration(
          labelText: 'Date',
          suffixIcon: Icon(Icons.calendar_today),
        ),
        onTap: () async {
          final selected = await pickSingleDate(
            context: context,
            initialDate: _date,
          );

          if (selected != null) {
            setState(() {
              _date = selected;
            });
          }
          _itemCodeFocus
              .requestFocus(); // After date picked, focus to Item Code
        },
      ),
    );
  }
}
