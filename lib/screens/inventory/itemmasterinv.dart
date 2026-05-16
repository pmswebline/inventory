import 'dart:io';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/inventory/item_controller.dart';
import '../../controllers/inventory/master_controller.dart';
import '../../core/api/api_client.dart';
import '../../models/inventory/item_model.dart';
import '../../models/inventory/settings/master_model.dart';

class ItemMasterScreen extends StatefulWidget {
  const ItemMasterScreen({super.key});

  @override
  State<ItemMasterScreen> createState() => _ItemMasterScreenState();
}

class _ItemMasterScreenState extends State<ItemMasterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _rate = TextEditingController();
  final _opening = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  final _tax = TextEditingController();
  final _search = TextEditingController();
  final ItemController itemCtrl = ItemController();
  final masterCtrl = MasterController();

  List<Item> _items = [];
  List<Item> _filtered = [];

  // Dropdowns
  String? _group;
  String? _subCategory;
  String? _brand;
  String? _unit;
  bool _stockable = true;

  int _autoCode = 1001;
  int? _editIndex;

  List<GroupModel> _groups = [];
  List<BrandModel> _brands = [];
  List<SubCategoryModel> _subCategories = [];

  final List<String> _units = [
    'PCS',
    'NOS',
    'UNIT',
    'PAIR',
    'SET',
    'DOZEN',
    'SCORE',
    'MG',
    'GM',
    'KG',
    'QUINTAL',
    'TON',
    'ML',
    'LTR',
    'GALLON',
    'BOX',
    'PACK',
    'BAG',
    'SACK',
    'BOTTLE',
    'CAN',
    'TIN',
    'JAR',
    'CARTON',
    'TRAY',
    'ROLL',
    'MM',
    'CM',
    'MTR',
    'INCH',
    'FEET',
    'SQFT',
    'SQM',
    'CFT',
    'CBM',
    'PLATE',
    'BOWL',
    'GLASS',
    'CUP',
    'PORTION',
    'SERVING',
    'DAY',
    'HOUR',
  ];

  GroupModel? _selectedGroup;
  SubCategoryModel? _selectedSubCategory;
  BrandModel? _selectedBrand;

  Future<void> _loadMasters() async {
    final groupsRes = await ApiClient.get('/api/inventory/groups');

    final subRes = await ApiClient.get('/api/inventory/subcategories');

    final brandRes = await ApiClient.get('/api/inventory/brands');

    _groups = List<Map<String, dynamic>>.from(groupsRes['data'])
        .map((e) => GroupModel.fromJson(e))
        .toList();

    _subCategories = List<Map<String, dynamic>>.from(subRes['data'])
        .map((e) => SubCategoryModel.fromJson(e))
        .toList();

    _brands = List<Map<String, dynamic>>.from(brandRes['data'])
        .map((e) => BrandModel.fromJson(e))
        .toList();

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _loadMasters();
    await _loadItems();
  }

  Future<void> _loadItems() async {
    await itemCtrl.load();
    _generateCode();
    setState(() {
      _items = itemCtrl.list;
      _filtered = _items;
    });
  }

  Future<void> _generateCode() async {
    final code = await itemCtrl.getNextCode();
    _code.text = code.toUpperCase();
  }

  void _clearForm() {
    _name.clear();
    _rate.clear();
    _opening.clear();
    _min.clear();
    _max.clear();
    _tax.clear();
    _group = null;
    _subCategory = null;
    _brand = null;
    _unit = null;
    _stockable = true;
    _editIndex = null;
    _autoCode++;
    _generateCode();
    setState(() {});
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      final model = Item(
          id: _editIndex == null ? 0 : _items[_editIndex!].id,
          itemCode: _code.text,
          itemName: _name.text,
          itemGroup: _selectedGroup!.groupName,
          subCategory: _selectedSubCategory!.subCategoryName ?? "",
          brand: _selectedBrand!.brandName,
          unit: _unit!,
          rate: double.parse(_rate.text),
          openingBalance: double.parse(_opening.text),
          minLevel: int.parse(_min.text),
          maxLevel: int.parse(_max.text),
          stockable: _stockable,
          tax: int.parse(_tax.text));

      if (_editIndex == null) {
        await itemCtrl.create(model);
      } else {
        await itemCtrl.update(model.id, model);
        _editIndex = null;
      }

      _clearForm();
      await _loadItems();
    } catch (e) {
      showErrorSnackbar(e.toString());
    }
  }

  void _editItem(int i) {
    final it = _filtered[i];

    _editIndex = _items.indexWhere((e) => e.id == it.id);

    _code.text = it.itemCode;
    _name.text = it.itemName;

    _selectedGroup = _groups.firstWhere(
      (g) => g.groupName == it.itemGroup,
      orElse: () => _groups.first,
    );

    _selectedSubCategory = _subCategories.firstWhere(
      (s) => s.subCategoryName == it.subCategory,
      orElse: () => _subCategories.first,
    );

    _selectedBrand = _brands.firstWhere(
      (b) => b.brandName == it.brand,
      orElse: () => _brands.first,
    );

    _unit = it.unit;

    _rate.text = it.rate.toString();
    _opening.text = it.openingBalance.toString();
    _min.text = it.minLevel.toString();
    _tax.text = it.tax.toString();
    _max.text = it.maxLevel.toString();
    _stockable = it.stockable;

    setState(() {});
  }

  Future<void> _deleteItem(int i) async {
    final id = _filtered[i].id;
    await itemCtrl.delete(id);
    await _loadItems();
  }

  void _searchItem(String q) async {
    await itemCtrl.load(q: q);
    setState(() => _filtered = itemCtrl.list);
  }

  // ================= UI =================
  Future<void> _exportExcel() async {
    var excel = Excel.createExcel();

    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.rename(defaultSheet, 'Items');
    }

    Sheet sheet = excel['Items'];

    sheet.appendRow([
      TextCellValue('Item Code'),
      TextCellValue('Item Name'),
      TextCellValue('Group'),
      TextCellValue('Sub Category'),
      TextCellValue('Brand'),
      TextCellValue('Unit'),
      TextCellValue('Rate'),
      TextCellValue('Tax'),
      TextCellValue('Opening'),
      TextCellValue('Min'),
      TextCellValue('Max'),
      TextCellValue('Stockable'),
    ]);

    for (var item in _items) {
      sheet.appendRow([
        TextCellValue(item.itemCode),
        TextCellValue(item.itemName),
        TextCellValue(item.itemGroup),
        TextCellValue(item.subCategory),
        TextCellValue(item.brand),
        TextCellValue(item.unit),
        DoubleCellValue(item.rate),
        IntCellValue(item.tax),
        DoubleCellValue(item.openingBalance),
        IntCellValue(item.minLevel),
        IntCellValue(item.maxLevel),
        TextCellValue(item.stockable ? 'YES' : 'NO'),
      ]);
    }

    // 🔥 SAVE IN DOWNLOADS WITH TIMESTAMP
    final directory =
        Directory('${Platform.environment['USERPROFILE']}\\Downloads');

    final fileName =
        'items_export_${DateTime.now().millisecondsSinceEpoch}.xlsx';

    final path = '${directory.path}\\$fileName';

    final file = File(path);

    final bytes = excel.encode();
    if (bytes == null) return;

    await file.writeAsBytes(bytes, flush: true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exported Successfully\nSaved at: $path')),
    );
  }

  Future<void> _importExcel() async {
    final res = await ApiClient.get('/api/inventory/items/can-import');
    if (res['canImport'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import allowed only on first setup')),
      );
      return;
    }

    final confirmReplace = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Replace Items From Excel'),
            content: const Text(
              'No transactions found. Existing item master data will be deleted first, then new Excel data will be imported.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Continue'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmReplace) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );

    if (result == null) return;

    final bytes = File(result.files.single.path!).readAsBytesSync();
    final excel = Excel.decodeBytes(bytes);

    List<Map<String, dynamic>> bulkData = [];

    for (var table in excel.tables.keys) {
      for (int i = 1; i < excel.tables[table]!.rows.length; i++) {
        final row = excel.tables[table]!.rows[i];

        bulkData.add({
          "item_code": row[0]?.value.toString(),
          "item_name": row[1]?.value.toString(),
          "item_group": row[2]?.value.toString(),
          "sub_category": row[3]?.value.toString(),
          "brand": row[4]?.value.toString(),
          "unit": row[5]?.value.toString(),
          "rate": double.parse(row[6]?.value.toString() ?? "0"),
          "tax": int.parse(row[7]?.value.toString() ?? "0"),
          "opening_balance": double.parse(row[8]?.value.toString() ?? "0"),
          "min_level": int.parse(row[9]?.value.toString() ?? "0"),
          "max_level": int.parse(row[10]?.value.toString() ?? "0"),
          "stockable": _parseStockable(row[11]?.value),
        });
      }
    }

    await ApiClient.post('/api/inventory/items/bulk-import', bulkData);

    await _loadItems();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Import Successful. Existing items replaced.'),
      ),
    );
  }

  bool _parseStockable(dynamic value) {
    final v = (value ?? '').toString().trim().toUpperCase();
    return v == 'YES' || v == 'TRUE' || v == '1' || v == 'Y';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Item Master'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Import Excel',
            onPressed: _importExcel,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export Excel',
            onPressed: _exportExcel,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _formCard(),
            const SizedBox(height: 14),
            _searchBar(),
            const SizedBox(height: 14),
            Expanded(
              child: _dataTable(),
            ),
          ],
        ),
      ),
    );
  }

  // ================= FORM =================

  Widget _formCard() {
    return _card(
      title: 'Item Information',
      child: Form(
        key: _formKey,
        child: Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _text(_code, 'Item Code', readOnly: true),
            _text(_name, 'Item Name'),

            // 🔵 GROUP
            SizedBox(
              width: 220,
              child: DropdownSearch<GroupModel>(
                selectedItem: _selectedGroup,
                items: (filter, infiniteScrollProps) {
                  final List<GroupModel> list = List<GroupModel>.from(_groups);

                  list.add(
                    GroupModel(
                      id: -1,
                      groupName: "+ Add New Group",
                    ),
                  );

                  return list;
                },
                itemAsString: (g) => g.groupName,
                compareFn: (a, b) => a.id == b.id,
                popupProps: const PopupProps.menu(
                  showSearchBox: true,
                ),
                decoratorProps: DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "Group",
                    prefixIcon: _selectedGroup == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.edit, size: 18),
                            tooltip: "Edit Group",
                            onPressed: _showEditGroupDialog,
                          ),
                  ),
                ),
                onChanged: (value) async {
                  if (value == null) return;

                  if (value.id == -1) {
                    _showAddGroupDialog();
                    return;
                  }

                  setState(() {
                    _selectedGroup = value;
                    _selectedSubCategory = null;
                  });
                },
              ),
            ),

            // 🟢 SUB CATEGORY
            SizedBox(
              width: 220,
              child: SizedBox(
                width: 220,
                child: DropdownSearch<SubCategoryModel>(
                  selectedItem: _selectedSubCategory,
                  items: (filter, infiniteScrollProps) {
                    if (_selectedGroup == null) return <SubCategoryModel>[];

                    final List<SubCategoryModel> list = _subCategories
                        .where((s) => s.groupId == _selectedGroup!.id)
                        .toList();

                    list.add(
                      SubCategoryModel(
                        id: -1,
                        groupId: _selectedGroup!.id,
                        subCategoryName: "+ Add New SubCategory",
                      ),
                    );

                    return list;
                  },
                  decoratorProps: DropDownDecoratorProps(
                    decoration: InputDecoration(
                      labelText: "Sub Category",
                      prefixIcon: _selectedSubCategory == null
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.edit, size: 18),
                              tooltip: "Edit Subcategory",
                              onPressed: _showEditSubCategoryDialog,
                            ),
                    ),
                  ),
                  itemAsString: (s) => s.subCategoryName,
                  compareFn: (a, b) => a.id == b.id,
                  onChanged: (value) async {
                    if (value == null) return;

                    if (value.id == -1) {
                      _showAddSubCategoryDialog();
                      return;
                    }

                    setState(() {
                      _selectedSubCategory = value;
                    });
                  },
                ),
              ),
            ),

            // 🟠 BRAND
            SizedBox(
              width: 220,
              child: DropdownSearch<BrandModel>(
                selectedItem: _selectedBrand,
                items: (filter, infiniteScrollProps) {
                  final List<BrandModel> list = List<BrandModel>.from(_brands);

                  list.add(
                    BrandModel(
                      id: -1,
                      brandName: "+ Add New Brand",
                    ),
                  );

                  return list;
                },
                itemAsString: (b) => b.brandName,
                compareFn: (a, b) => a.id == b.id,
                popupProps: const PopupProps.menu(
                  showSearchBox: true,
                ),
                decoratorProps: DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "Brand",
                    prefixIcon: _selectedBrand == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.edit, size: 18),
                            tooltip: "Edit Brand",
                            onPressed: _showEditBrandDialog,
                          ),
                  ),
                ),
                onChanged: (value) async {
                  if (value == null) return;

                  if (value.id == -1) {
                    _showAddBrandDialog();
                    return;
                  }

                  setState(() {
                    _selectedBrand = value;
                  });
                },
              ),
            ),
            SizedBox(
              width: 220,
              child: DropdownSearch<String>(
                selectedItem: _unit,
                items: (filter, infiniteScrollProps) => _units,
                popupProps: const PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: TextFieldProps(
                    decoration: InputDecoration(
                      hintText: "Search unit...",
                    ),
                  ),
                ),
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "Unit",
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _unit = value;
                  });
                },
              ),
            ),

            _text(_rate, 'Rate', isDouble: true),
            _text(_tax, 'Tax %', isInt: true),
            _text(_opening, 'Opening Balance',
                isDouble: true, readOnly: _editIndex == null ? false : true),
            _text(_min, 'Min Level', isInt: true),
            _text(_max, 'Max Level', isInt: true),

            SizedBox(
              width: 220,
              child: SwitchListTile(
                title: const Text('Stockable'),
                value: _stockable,
                onChanged: (v) => setState(() => _stockable = v),
              ),
            ),

            FilledButton.icon(
              icon: const Icon(Icons.save),
              label: Text(_editIndex == null ? 'Save Item' : 'Update Item'),
              onPressed: _saveItem,
            ),

            OutlinedButton(
              onPressed: _clearForm,
              child: const Text('Clear'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditBrandDialog() async {
    if (_selectedBrand == null) return;

    final TextEditingController nameCtrl =
        TextEditingController(text: _selectedBrand!.brandName);

    bool isLoading = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Edit Brand"),
              content: TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Brand Name"),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) return;

                          setStateDialog(() => isLoading = true);

                          await ApiClient.put(
                            '/api/inventory/brands/${_selectedBrand!.id}',
                            {
                              "brand_name": nameCtrl.text.trim(),
                            },
                          );

                          Navigator.pop(context);

                          await _loadMasters();

                          final updated = _brands.firstWhere(
                            (b) => b.id == _selectedBrand!.id,
                            orElse: () => _selectedBrand!,
                          );

                          setState(() {
                            _selectedBrand = updated;
                          });
                        },
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditSubCategoryDialog() async {
    if (_selectedSubCategory == null) return;

    final TextEditingController nameCtrl =
        TextEditingController(text: _selectedSubCategory!.subCategoryName);

    bool isLoading = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Edit SubCategory"),
              content: TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(labelText: "SubCategory Name"),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) return;

                          setStateDialog(() => isLoading = true);

                          await ApiClient.put(
                            '/api/inventory/subcategories/${_selectedSubCategory!.id}',
                            {
                              "subcategory_name": nameCtrl.text.trim(),
                            },
                          );

                          Navigator.pop(context);

                          await _loadMasters();

                          final updated = _subCategories.firstWhere(
                            (s) => s.id == _selectedSubCategory!.id,
                            orElse: () => _selectedSubCategory!,
                          );

                          setState(() {
                            _selectedSubCategory = updated;
                          });
                        },
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditGroupDialog() async {
    if (_selectedGroup == null) return;

    final TextEditingController nameCtrl =
        TextEditingController(text: _selectedGroup!.groupName);

    bool isLoading = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Edit Group"),
              content: TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Group Name"),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) return;

                          setStateDialog(() => isLoading = true);

                          await ApiClient.put(
                            '/api/inventory/groups/${_selectedGroup!.id}',
                            {
                              "group_name": nameCtrl.text.trim(),
                            },
                          );

                          Navigator.pop(context);

                          await _loadMasters();

                          // 🔥 Re-select updated group
                          final updated = _groups.firstWhere(
                            (g) => g.id == _selectedGroup!.id,
                            orElse: () => _selectedGroup!,
                          );

                          setState(() {
                            _selectedGroup = updated;
                          });
                        },
                  child: isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddGroupDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Add Group"),
              content: SizedBox(
                width: 300,
                child: TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Group Name",
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) return;

                          setStateDialog(() => isLoading = true);

                          await masterCtrl.createGroup(
                            nameCtrl.text.trim(),
                          );
                          await _loadMasters();
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Group Added")),
                          );
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddSubCategoryDialog() {
    if (_selectedGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select Group First")),
      );
      return;
    }

    final TextEditingController nameCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Add SubCategory"),
              content: SizedBox(
                width: 300,
                child: TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: "SubCategory Name",
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) return;

                          setStateDialog(() => isLoading = true);

                          await masterCtrl.createSubCategory(
                            _selectedGroup!.id,
                            nameCtrl.text.trim(),
                          );
                          await _loadMasters();
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("SubCategory Added")),
                          );
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddBrandDialog() {
    final TextEditingController nameCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Add Brand"),
              content: SizedBox(
                width: 300,
                child: TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Brand Name",
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) return;

                          setStateDialog(() => isLoading = true);

                          await masterCtrl.createBrand(
                            nameCtrl.text.trim(),
                          );
                          await _loadMasters();

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Brand Added")),
                          );
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= SEARCH =================

  Widget _searchBar() {
    return Center(
      child: Container(
        width: 420,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _search,
          onChanged: _searchItem,
          decoration: const InputDecoration(
            hintText: 'Search item (code, name, group, brand)',
            prefixIcon: Icon(Icons.search),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  // ================= TABLE =================
  Widget _dataTable() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: constraints.maxHeight,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                dataRowMinHeight: 44,
                dataRowMaxHeight: 54,
                columns: const [
                  DataColumn(label: Text('Code')),
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Group')),
                  DataColumn(label: Text('Sub Category')),
                  DataColumn(label: Text('Brand')),
                  DataColumn(label: Text('Unit')),
                  DataColumn(label: Text('Rate')),
                  DataColumn(label: Text('Tax')),
                  DataColumn(label: Text('Opening')),
                  DataColumn(label: Text('Min')),
                  DataColumn(label: Text('Max')),
                  DataColumn(label: Text('Stock')),
                  DataColumn(label: Text('Action')),
                ],
                rows: List.generate(_filtered.length, (i) {
                  final it = _filtered[i];
                  return DataRow(
                    color: WidgetStateProperty.all(
                        i.isEven ? Colors.grey.shade50 : Colors.white),
                    cells: [
                      DataCell(Text(it.itemCode)),
                      DataCell(Text(it.itemName)),
                      DataCell(Text(it.itemGroup)),
                      DataCell(Text(it.subCategory)),
                      DataCell(Text(it.brand)),
                      DataCell(Text(it.unit)),
                      DataCell(Text(it.rate.toStringAsFixed(2))),
                      DataCell(Text(it.tax.toStringAsFixed(0))),
                      DataCell(Text(it.openingBalance.toStringAsFixed(2))),
                      DataCell(Text(it.minLevel.toString())),
                      DataCell(Text(it.maxLevel.toString())),
                      DataCell(Icon(
                        it.stockable ? Icons.check_circle : Icons.cancel,
                        color: it.stockable ? Colors.green : Colors.red,
                        size: 18,
                      )),
                      DataCell(Row(
                        children: [
                          IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _editItem(i)),
                          IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteItem(i)),
                        ],
                      )),
                    ],
                  );
                }),
              ),
            ),
          ),
        );
      },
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

  Widget _text(
    TextEditingController c,
    String l, {
    bool isInt = false,
    bool isDouble = false,
    bool readOnly = false,
  }) {
    return SizedBox(
      width: 220,
      child: TextFormField(
        controller: c,
        readOnly: readOnly,
        keyboardType: isInt
            ? TextInputType.number
            : isDouble
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
        inputFormatters: isInt
            ? [FilteringTextInputFormatter.digitsOnly]
            : isDouble
                ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))]
                : [],
        decoration: InputDecoration(
          labelText: l,
          filled: true,
          fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
        ),
        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget _drop(
    String l,
    List<String> items,
    String? val,
    ValueChanged<String?> onChanged,
  ) {
    return SizedBox(
      width: 220,
      child: DropdownButtonFormField<String>(
        initialValue: val,
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(labelText: l),
        validator: (v) => v == null ? 'Required' : null,
      ),
    );
  }
}
