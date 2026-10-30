class PurchaseItem {
  final int itemId;
  final String itemCode;
  final String itemName;
  final String brand;
  final String unit;
  double qty;
  double rate;
  String department;
  final int tax;

  PurchaseItem({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.brand,
    required this.unit,
    required this.qty,
    required this.rate,
    required this.department,
    required this.tax,
  });

  double get amount => qty * rate;
  double get taxAmount => amount * tax / 100;
  double get netAmount => amount + taxAmount;

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      itemId: json['item_id'],
      itemCode: json['item_code'] ?? '',
      itemName: json['item_name'] ?? '',
      brand: json['brand'] ?? '',
      unit: json['unit'] ?? '',
      qty: double.parse(json['qty'].toString()),
      rate: double.parse(json['rate'].toString()),
      department: json['department'] ?? '',
      tax: int.tryParse(json['tax']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'item_id': itemId,
        'item_code': itemCode,
        'item_name': itemName,
        'brand': brand,
        'unit': unit,
        'qty': qty,
        'rate': rate,
        'department': department,
        'tax': tax
      };
}
