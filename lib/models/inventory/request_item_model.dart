class RequestItem {
  String code;
  String name;
  String brand;
  String unit;
  double qty;
  double rate;
  String type;
  int itemid;
  int tax;

  RequestItem({
    required this.code,
    required this.name,
    this.brand = '',
    required this.unit,
    required this.qty,
    required this.rate,
    required this.type,
    required this.itemid,
    required this.tax,
  });

  double get amount => qty * rate;
  double get taxAmount => amount * tax / 100;
  double get netAmount => amount + taxAmount;
}

class RequestItemReport {
  final String itemName;
  final String brand;
  final double qty;
  final double rate;
  final double tax;
  final double amount;
  final double taxAmount;
  final double netAmount;

  RequestItemReport({
    required this.itemName,
    required this.brand,
    required this.qty,
    required this.rate,
    required this.tax,
    required this.amount,
    required this.taxAmount,
    required this.netAmount,
  });

  factory RequestItemReport.fromJson(Map<String, dynamic> json) {
    return RequestItemReport(
      itemName: json['item_name'] ?? '',
      brand: json['brand'] ?? '',
      qty: double.parse(json['qty'].toString()),
      rate: double.parse(json['rate'].toString()),
      tax: double.tryParse(json['tax']?.toString() ?? '') ?? 0,
      amount: double.parse(json['amount'].toString()),
      taxAmount: double.tryParse(json['tax_amount']?.toString() ?? '') ?? 0,
      netAmount: double.tryParse(json['net_amount']?.toString() ?? '') ??
          double.parse(json['amount'].toString()),
    );
  }
}

class RequestItemnew {
  final int id;
  final int itemId;
  final String name;
  final String brand;
  final String unit;
  final double qty;
  final double rate;
  final int tax;
  double get amount => qty * rate;
  double get taxAmount => amount * tax / 100;
  double get netAmount => amount + taxAmount;

  RequestItemnew({
    required this.id,
    required this.itemId,
    required this.name,
    this.brand = '',
    required this.unit,
    required this.qty,
    required this.rate,
    required this.tax,
  });

  factory RequestItemnew.fromJson(Map<String, dynamic> json) {
    return RequestItemnew(
      id: json['id'],
      itemId: json['item_id'],
      name: json['item_master']?['item_name'] ?? '',
      brand: json['item_master']?['brand'] ?? json['brand'] ?? '',
      unit: json['item_master']?['unit'] ?? '',
      qty: double.tryParse(json['qty'].toString()) ?? 0,
      rate: double.tryParse(json['rate'].toString()) ?? 0,
      tax: int.tryParse(json['tax']?.toString() ?? '') ?? 0,
    );
  }
}
