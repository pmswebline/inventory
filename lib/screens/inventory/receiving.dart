import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:inventory/utils/date_picker_helper.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/issue_controller.dart';
import '../../controllers/inventory/item_controller.dart';
import '../../controllers/inventory/receiving_controller.dart';
import '../../controllers/inventory/request_controller.dart';
import '../../controllers/inventory/supplier_controller.dart';
import '../../controllers/purchase/purchase_order_controller.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../core/api/api_client.dart';
import '../../core/auth/token_storage.dart';
import '../../models/inventory/item_model.dart';
import '../../models/inventory/receive_item_model.dart';
import '../../models/inventory/stock_location_model.dart';
import '../../widgets/scrollable_data_table.dart';

class ReceivingScreen extends StatefulWidget {
  const ReceivingScreen({super.key});

  @override
  State<ReceivingScreen> createState() => _ReceivingScreenState();
}

class _ReceivingScreenState extends State<ReceivingScreen> {
  final ctrl = ReceivingController();

  final supplierCtrl = SupplierController();
  final itemCtrl = ItemController();
  final poCtrl = PurchaseOrderController();
  final depctrl = IssueController();
  final requestCtrl = RequestController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';
  String? _selectedItemName;
  int? _selectedBrandItemId;
  List<Item> _filteredBrands = [];
  StockLocationdata? _selectedDepartment;
  bool _isStockable = true;
  List<dynamic> poList = [];

  // NEW: State variable to prevent double-submits
  bool _isSaving = false;

  // NEW: ================= FOCUS NODES =================
  final FocusNode _dateFocus = FocusNode();
  final FocusNode _poFocus = FocusNode();
  final FocusNode _supplierFocus = FocusNode();
  final FocusNode _billFocus = FocusNode();

  final FocusNode _itemCodeFocus = FocusNode();
  final FocusNode _itemNameFocus = FocusNode();
  final FocusNode _brandFocus = FocusNode();
  final FocusNode _qtyFocus = FocusNode();
  final FocusNode _rateFocus = FocusNode();
  final FocusNode _taxFocus = FocusNode();
  final FocusNode _expDateFocus = FocusNode();
  final FocusNode _departmentFocus = FocusNode();
  final FocusNode _addBtnFocus = FocusNode();
  final FocusNode _saveBtnFocus = FocusNode();

  // NEW: GlobalKeys to control the DropdownSearch widgets programmatically
  final GlobalKey<DropdownSearchState<int>> _supplierSearchKey =
      GlobalKey<DropdownSearchState<int>>();
  final GlobalKey<DropdownSearchState<String>> _itemSearchKey =
      GlobalKey<DropdownSearchState<String>>();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _loadNextGrn();

    // NEW: Auto-focus the Date field when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dateFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    // NEW: Always dispose FocusNodes to prevent memory leaks
    _dateFocus.dispose();
    _poFocus.dispose();
    _supplierFocus.dispose();
    _billFocus.dispose();
    _itemCodeFocus.dispose();
    _itemNameFocus.dispose();
    _brandFocus.dispose();
    _qtyFocus.dispose();
    _rateFocus.dispose();
    _taxFocus.dispose();
    _expDateFocus.dispose();
    _departmentFocus.dispose();
    _addBtnFocus.dispose();
    _saveBtnFocus.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await supplierCtrl.load();
    await depctrl.getdepartment();
    await itemCtrl.load();
    _loadPropertyInfo();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });
    poList = await poCtrl.list();
    setState(() {});
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
  }

  Future<void> _loadNextGrn() async {
    try {
      final res = await ApiClient.get(
          "/api/receiving/next-grn?date=${_date.toIso8601String()}");
      if (res['success']) {
        _sno.text = res['data']['number'];
      }
    } catch (e) {
      showErrorSnackbar(e.toString());
    }
  }

  // ================= HEADER =================
  final _sno = TextEditingController(text: '1276');
  final _manualNo = TextEditingController(text: '1276');
  final _supplierBill = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  String? _poNo;

  // ================= ITEM =================
  final _code = TextEditingController();
  final _unit = TextEditingController(text: 'PCS');
  final _qty = TextEditingController();
  final _rate = TextEditingController();
  final _tax = TextEditingController();
  DateTime _expDate = DateTime.now();

  int? _editIndex;
  final List<ReceiveItem> _items = [];

  int? _supplierId;
  int? _selectedPoId;

  String? _selectedSupplier;

  // ================= CALC =================
  double get totalAmount => _items.fold(0, (s, e) => s + e.amount);
  double get totalGST => _items.fold(0, (s, e) => s + e.gst);
  double get netAmount => totalAmount + totalGST;

  String get _documentStatus {
    if (_items.isEmpty) return 'CLOSED';

    final statuses = _items.map((e) => e.status.toUpperCase()).toList();
    if (statuses.every((e) => e == 'CLOSED')) return 'CLOSED';
    if (statuses.every((e) => e == 'OPEN')) return 'OPEN';
    return 'PARTIAL';
  }

  void _updateItemStatus(int index, String status) {
    final current = _items[index];
    setState(() {
      _items[index] = ReceiveItem(
        itemId: current.itemId,
        code: current.code,
        name: current.name,
        brand: current.brand,
        unit: current.unit,
        qty: current.qty,
        rate: current.rate,
        tax: current.tax,
        expiryDate: current.expiryDate,
        department: current.department,
        status: status,
      );
    });
  }

  // ================= ADD / MODIFY =================
  Future<void> _saveItem() async {
    if (_qty.text.isEmpty || (double.parse(_qty.text) == 0)) {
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

    final item = ReceiveItem(
      code: _code.text,
      name: _selectedItemName!,
      brand:
          _filteredBrands.firstWhere((e) => e.id == _selectedBrandItemId).brand,
      unit: _unit.text,
      qty: double.parse(_qty.text),
      rate: double.parse(_rate.text),
      tax: double.parse(_tax.text.isEmpty ? "0" : _tax.text),
      itemId: _selectedBrandItemId.toString(),
      department: !_isStockable ? _selectedDepartment!.id.toString() : "",
      status: _editIndex == null ? 'CLOSED' : _items[_editIndex!].status,
    );

    setState(() {
      if (_editIndex == null) {
        _items.add(item);
      } else {
        _items[_editIndex!] = item;
        _editIndex = null;
      }
    });

    // NEW: "Add More" Loop logic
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
      _itemCodeFocus.requestFocus();
    } else {
      _clearItem();
      _saveBtnFocus.requestFocus();
    }
  }

  Future<void> _saveReceiving() async {
    // NEW: Double-Submit Prevention
    if (_isSaving) return;

    if (_supplierId == null || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Supplier and items required')),
      );
      return;
    }

    // NEW: Deflect focus to prevent accidental mashing
    _itemNameFocus.requestFocus();

    setState(() {
      _isSaving = true;
    });

    final nextNo = await requestCtrl.getNextRequestNo();
    final requestNo = nextNo;

    try {
      await ctrl.createReceiving(
        grnNo: _sno.text,
        manualNo: _manualNo.text,
        poNo: _selectedPoId,
        supplierId: _supplierId!,
        receiptDate: _date,
        supplierBillNo: _supplierBill.text,
        status: _documentStatus,
        items: _items
            .map((e) => {
                  "item_id": e.itemId,
                  "code": e.code,
                  "name": e.name,
                  "brand": e.brand,
                  "unit": e.unit,
                  "qty": e.qty,
                  "rate": e.rate,
                  "tax": e.tax,
                  "expiry_date": DateFormat('yyyy-MM-dd').format(_expDate),
                  "status": e.status
                })
            .toList(),
      );

      final departmentItems = _items
          .where(
              (e) => e.department != null && e.department.toString().isNotEmpty)
          .toList();

      if (departmentItems.isNotEmpty) {
        String depname = "";
        final deptId = int.tryParse(departmentItems.first.department ?? "");

        if (deptId != null) {
          final dept = depctrl.departments
              .where((e) => e.id == deptId)
              .cast<StockLocationdata?>()
              .firstOrNull;
          if (dept != null) {
            depname = dept.locationName;
          }
        }

        final requestPayload = {
          "department": depname,
          "request_date": _date.toIso8601String(),
          "open_request_no": requestNo,
          "status": "OPEN",
          "items": departmentItems
              .map((e) => {
                    "item_id": e.itemId,
                    "code": e.code,
                    "qty": e.qty,
                    "rate": e.rate,
                    "status": "OPEN",
                  })
              .toList()
        };
        await requestCtrl.createRequest(requestPayload);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('GRN Saved Successfully')),
      );

      final shouldPrint = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Print GRN"),
          content: const Text("Do you want to print this GRN?"),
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
        await _printReceiving();
      }

      _finalclearItem();
      _dateFocus.requestFocus(); // Focus back to top for new Receiving
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("bill_no must be unique ${e.toString()}")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _editItem(int i) {
    final r = _items[i];
    _editIndex = i;
    _code.text = r.code;
    _selectedItemName = r.name;

    _filteredBrands = itemCtrl.list.where((e) => e.itemName == r.name).toList();

    final id = int.tryParse(r.itemId);
    if (_filteredBrands.any((e) => e.id == id)) {
      _selectedBrandItemId = id;
    } else {
      _selectedBrandItemId = null;
    }
    _unit.text = r.unit;
    _qty.text = r.qty.toString();
    _rate.text = r.rate.toString();
    _tax.text = r.tax.toString();
    final hasDepartment =
        r.department != null && r.department!.trim().isNotEmpty;
    _isStockable = !hasDepartment;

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
    _itemNameFocus.requestFocus(); // NEW: Focus jumps to Item Name for editing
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
    _selectedBrandItemId = null;
    _isStockable = true;
    _selectedDepartment = null;
    setState(() {});
  }

  Future<void> _finalclearItem() async {
    poList = await poCtrl.list();
    setState(() {
      _selectedBrandItemId = null;
      _selectedItemName = null;
      _supplierId = null;
      _supplierBill.clear();
      _selectedPoId = null;
      _code.clear();
      _qty.clear();
      _rate.clear();
      _tax.clear();
      _unit.clear();
      _editIndex = null;
      _items.clear();
    });
    _loadNextGrn();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Receive Details'),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: ctrl,
        builder: (_, __) {
          return _mainBody();
        },
      ),
    );
  }

  Widget _mainBody() {
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _headerCard(),
            const SizedBox(height: 12),
            _itemEntryCard(),
            const SizedBox(height: 12),
            Expanded(child: _tableCard()),
            const SizedBox(height: 12),
            _footerCard(),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _headerCard() {
    return _card(
      title: 'Receiving Information',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _field(_sno, 'S.No', readOnly: true),
          _dateField(),

          SizedBox(
            width: 220,
            // UPDATED: PO Focus
            child: DropdownButtonFormField<int>(
              focusNode: _poFocus,
              initialValue: _selectedPoId,
              items: poList.map<DropdownMenuItem<int>>((po) {
                return DropdownMenuItem(
                  value: po['id'],
                  child: Text(po['po_no']),
                );
              }).toList(),
              onChanged: (v) async {
                final po = await poCtrl.getById(v!);

                setState(() {
                  _selectedPoId = v;
                  _supplierId = po['supplier_id'];
                  _items.clear();

                  final selected = supplierCtrl.list
                      .where((s) => s.id == _supplierId)
                      .toList();
                  _selectedSupplier =
                      selected.isNotEmpty ? selected.first.supplierName : null;

                  for (var i in po['items']) {
                    if ((i['status'] ?? 'OPEN').toString().toUpperCase() ==
                        'CLOSED') {
                      continue;
                    }
                    _items.add(
                      ReceiveItem(
                          code: i['item_code'],
                          name: i['item_name'],
                          brand: i['brand'],
                          unit: i['unit'],
                          qty: double.parse(i['qty'].toString()),
                          rate: double.parse(i['rate']),
                          tax: i['tax'] != null
                              ? double.parse(i['tax'].toString() ?? "0")
                              : 0,
                          itemId: i['item_id'].toString(),
                          department: i['department'],
                          status: (i['status'] == null ||
                                  i['status'].toString().toUpperCase() ==
                                      'OPEN')
                              ? 'CLOSED'
                              : i['status'].toString().toUpperCase()),
                    );
                  }
                });
                _billFocus
                    .requestFocus(); // Focus Supplier Bill directly since Supplier is filled
              },
              decoration: const InputDecoration(labelText: 'PO No'),
            ),
          ),
          SizedBox(
            width: 260,
            // UPDATED: Supplier DropdownSearch with Enter Key support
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
                  _billFocus.requestFocus(); // Focus Bill after supplier
                },
              ),
            ),
          ),

          // UPDATED: Bill field pushes to Item Code on Enter
          _field(_supplierBill, 'Supplier Bill',
              focusNode: _billFocus,
              onSubmit: () => _itemCodeFocus.requestFocus()),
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
          // UPDATED: Item Code catches Enter
          SizedBox(
            width: 200,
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
            // UPDATED: Item Name handles Enter and ArrowLeft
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
            // UPDATED: Brand handles ArrowLeft to jump to Item Name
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

          // UPDATED: Keyboard-friendly number fields
          _number(_qty, 'Qty',
              focusNode: _qtyFocus,
              prevNode: _brandFocus,
              onSubmit: () => _rateFocus.requestFocus()),
          _number(_rate, 'Rate',
              focusNode: _rateFocus,
              prevNode: _qtyFocus,
              onSubmit: () => _taxFocus.requestFocus()),
          _number(_tax, 'Tax %',
              focusNode: _taxFocus,
              prevNode: _rateFocus,
              onSubmit: () => _expDateFocus.requestFocus()),

          _dateFieldexp(),

          if (!_isStockable)
            SizedBox(
              width: 260,
              // UPDATED: Department catches ArrowLeft
              child: Focus(
                onKeyEvent: (node, event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    _expDateFocus.requestFocus();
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

  // UPDATED: Exp Date field wrapped in Focus for Reverse Arrow navigation
  Widget _dateFieldexp() {
    return SizedBox(
      width: 180,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            _taxFocus.requestFocus();
            return KeyEventResult.handled;
          }
          // Optional: Open date picker on enter (Enter automatically triggers onTap natively if focused)
          return KeyEventResult.ignored;
        },
        child: TextField(
          focusNode: _expDateFocus,
          readOnly: true,
          controller: TextEditingController(
            text: DateFormat('dd-MMM-yyyy').format(_expDate),
          ),
          decoration: const InputDecoration(
            labelText: 'Exp Date',
            suffixIcon: Icon(Icons.calendar_today),
          ),
          onTap: () async {
            final selected = await pickSingleDate(
              context: context,
              initialDate: _expDate,
            );

            if (selected != null) {
              setState(() {
                _expDate = selected;
              });
            }

            // Advance after picking date
            if (!_isStockable) {
              _departmentFocus.requestFocus();
            } else {
              _addBtnFocus.requestFocus();
            }
          },
        ),
      ),
    );
  }

  // ================= TABLE =================
  Widget _tableCard() {
    return LayoutBuilder(builder: (context, constraints) {
      return SizedBox(
          height: constraints.maxHeight,
          child: ScrollableDataTable(child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                columns: const [
                  DataColumn(label: Text('S.No')),
                  DataColumn(label: Text('Code')),
                  DataColumn(label: Text('Item')),
                  DataColumn(label: Text('Brand')),
                  DataColumn(label: Text('Unit')),
                  DataColumn(label: Text('Rate')),
                  DataColumn(label: Text('Gst %')),
                  DataColumn(label: Text('Qty')),
                  DataColumn(label: Text('Amount (Incl. GST)')),
                  DataColumn(label: Text('Supplier')),
                  DataColumn(label: Text('Department')),
                  DataColumn(label: Text('Status')),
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
                      DataCell(Text(r.code)),
                      DataCell(Text(r.name)),
                      DataCell(Text(r.brand)),
                      DataCell(Text(r.unit)),
                      DataCell(Text(r.rate.toString())),
                      DataCell(Text(r.tax.toString())),
                      DataCell(Text(r.qty.toString())),
                      DataCell(Text(r.netAmount.toStringAsFixed(2))),
                      DataCell(Text(_selectedSupplier ?? '')),
                      DataCell(Text(depname)),
                      DataCell(
                        DropdownButton<String>(
                          value: r.status,
                          items: const ['OPEN', 'PARTIAL', 'CLOSED']
                              .map((e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              _updateItemStatus(i, value);
                            }
                          },
                        ),
                      ),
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
          _totalChip('Amount', totalAmount),
          _totalChip('GST', totalGST),
          _totalChip('Net', netAmount, highlight: true),
          const Spacer(),
          Text(
            'Document Status: $_documentStatus',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),

          // UPDATED: Keyboard-friendly Save Button w/ Loading Lockout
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
            onPressed: _isSaving ? null : _saveReceiving,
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

  Future<void> _printReceiving() async {
    final pdf = pw.Document();
    final supplier = supplierCtrl.list.firstWhere((e) => e.id == _supplierId);

    final property = propertyCtrl.data;
    final selectedPo = poList.firstWhere(
      (po) => po['id'] == _selectedPoId,
      orElse: () => null,
    );
    final poNumber = selectedPo != null ? selectedPo['po_no'] : '';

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
                      property!.propertyName,
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(property.address),
                    pw.Text("GSTIN: ${property.gstNo}"),
                    pw.Text("Mobile: ${property.mobile}"),
                  ],
                ),
              ),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Text(
                  "GOODS RECEIPT NOTE",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= INFO SECTION =================
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("GRN No: ${_sno.text}"),
                  pw.Text("Date: ${DateFormat('dd-MMM-yyyy').format(_date)}"),
                  pw.Text("PO No: ${poNumber ?? ''}"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Supplier: ${supplier.supplierName}"),
                  pw.Text("Bill No: ${_supplierBill.text}"),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= ITEM TABLE =================
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(25),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(1),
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
                  _cell("GST %"),
                  _cell("Amount (Incl. GST)"),
                ],
              ),
              ...List.generate(_items.length, (i) {
                final r = _items[i];
                return pw.TableRow(
                  children: [
                    _cell("${i + 1}"),
                    _cell(r.name),
                    _cell(r.brand),
                    _cell(r.unit),
                    _cell(r.qty.toString()),
                    _cell(r.rate.toStringAsFixed(2)),
                    _cell(r.tax.toStringAsFixed(2)),
                    _cell(r.netAmount.toStringAsFixed(2)),
                  ],
                );
              })
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= TOTALS =================
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 250,
              child: pw.Column(
                children: [
                  _total("Sub Total", totalAmount),
                  _total("GST", totalGST),
                  pw.Divider(),
                  _total("Net Amount", netAmount, bold: true),
                ],
              ),
            ),
          ),

          pw.SizedBox(height: 30),

          /// ================= FOOTER =================
          pw.Text(
            "Goods received in good condition.",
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
        pw.Text(label,
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text(value.toStringAsFixed(2),
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }

  // ================= COMMON UI =================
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

  // UPDATED: Accepts FocusNode and Submit callback
  Widget _field(TextEditingController c, String l,
          {bool readOnly = false,
          FocusNode? focusNode,
          VoidCallback? onSubmit}) =>
      SizedBox(
        width: 200,
        child: TextField(
          focusNode: focusNode,
          controller: c,
          readOnly: readOnly,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            if (onSubmit != null) onSubmit();
          },
          onEditingComplete: onSubmit == null ? _nextFocus : null,
          decoration: InputDecoration(labelText: l),
        ),
      );

  // UPDATED: Now supports reverse arrow navigation like the other screens
  Widget _number(TextEditingController c, String l,
          {FocusNode? focusNode,
          FocusNode? prevNode,
          VoidCallback? onSubmit}) =>
      SizedBox(
        width: 120,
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
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d*\.?\d{0,2}'),
              ),
            ],
            controller: c,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) {
              if (onSubmit != null) onSubmit();
            },
            decoration: InputDecoration(labelText: l),
          ),
        ),
      );

  void _nextFocus() {
    FocusScope.of(context).nextFocus();
  }

  Widget _dateField() {
    return SizedBox(
      width: 180,
      child: TextField(
        focusNode: _dateFocus, // UPDATED Focus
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
          _poFocus.requestFocus(); // Move onto the PO Selector automatically
        },
      ),
    );
  }

  Widget _totalChip(String label, double value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Chip(
        backgroundColor:
            highlight ? Colors.green.shade100 : Colors.grey.shade200,
        label: Text(
          '$label : ${value.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
