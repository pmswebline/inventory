class ExpiryReportItem {
  final String itemCode;
  final String itemName;
  final String brand;
  final String unit;
  final DateTime? expiryDate;
  final double receivedQty;
  final double availableQty;
  final int daysLeft;

  ExpiryReportItem({
    required this.itemCode,
    required this.itemName,
    required this.brand,
    required this.unit,
    required this.expiryDate,
    required this.receivedQty,
    required this.availableQty,
    required this.daysLeft,
  });

  factory ExpiryReportItem.fromJson(Map<String, dynamic> json) {
    return ExpiryReportItem(
      itemCode: json['item_code'] ?? '',
      itemName: json['item_name'] ?? '',
      brand: json['brand'] ?? '',
      unit: json['unit'] ?? '',
      expiryDate: json['expiry_date'] != null
          ? DateTime.tryParse(json['expiry_date'].toString())
          : null,
      receivedQty: double.tryParse(json['received_qty'].toString()) ?? 0,
      availableQty: double.tryParse(json['available_qty'].toString()) ?? 0,
      daysLeft: int.tryParse(json['days_left'].toString()) ?? 0,
    );
  }
}