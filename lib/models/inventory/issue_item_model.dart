class IssueItem {
  final int itemId;
  final String itemCode;
  final String itemName;
  final String brand;
  final String unit;
  final double qty;
  final double rate;
  final double tax;
  final String type;
  final String status;

  IssueItem({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    this.brand = '',
    required this.unit,
    required this.qty,
    required this.rate,
    required this.tax,
    required this.type,
    this.status = 'CLOSED',
  });

  double get amount => qty * rate;
  double get gst => amount * tax / 100;
  double get netAmount => amount + gst;

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'item_code': itemCode,
      'item_name': itemName,
      'brand': brand,
      'unit': unit,
      'qty': qty,
      'rate': rate,
      'tax': tax,
      'type': type,
      'status': status,
    };
  }
}
