class GrnItem {
  final int grnItemId;
  final int itemId;
  final String itemCode;
  final String itemName;
  final String brand;
  final String unit;
  final double qty;
  final double rate;
  final double tax;

  GrnItem({
    required this.grnItemId,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    this.brand = '',
    required this.unit,
    required this.qty,
    required this.rate,
    required this.tax,
  });

  factory GrnItem.fromJson(Map<String, dynamic> json) {
    return GrnItem(
      grnItemId: json['id'],
      itemId: json['item_id'],
      itemCode: json['item_master']?['item_code'] ?? json['item_code'] ?? '',
      itemName: json['item_master']?['item_name'] ?? json['item_name'] ?? '',
      brand: json['brand'] ?? json['item_master']?['brand'] ?? '',
      unit: json['item_master']?['unit'] ?? json['unit'] ?? '',
      qty: double.parse(json['qty'].toString()),
      rate: double.parse(json['rate'].toString()),
      tax: double.tryParse(json['tax'].toString()) ?? 0,
    );
  }

  double get amount => qty * rate;
  double get taxAmount => amount * tax / 100;
  double get netAmount => amount + taxAmount;
}

class SupplierReturnItemPayload {
  final int grnItemId;
  final int itemId;
  final String itemCode;
  final double qty;
  final double rate;
  final String? remarks;

  SupplierReturnItemPayload({
    required this.grnItemId,
    required this.itemId,
    required this.itemCode,
    required this.qty,
    required this.rate,
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      'grn_item_id': grnItemId,
      'item_id': itemId,
      'item_code': itemCode,
      'qty': qty,
      'rate': rate,
      'remarks': remarks,
    };
  }
}
