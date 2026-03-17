class StockInModel {
  final int inwardsNo;
  final DateTime date;
  final int billNo;
  final String supplier;
  final String supplierBill;
  final String itemName;
  final String brand;
  final String unit;
  final double rate;
  final double qty;
  final double gst;

  StockInModel({
    required this.inwardsNo,
    required this.date,
    required this.billNo,
    required this.supplier,
    required this.supplierBill,
    required this.itemName,
    required this.brand,
    required this.unit,
    required this.rate,
    required this.qty,
    required this.gst,
  });

  factory StockInModel.fromJson(Map<String, dynamic> json) {
    return StockInModel(
      inwardsNo: json['inwards_no'],
      date: DateTime.parse(json['date']),
      billNo: json['bill_no'] ?? 0,
      supplier: json['supplier'] ?? '',
      supplierBill: json['supplier_bill'] ?? '',
      itemName: json['item_name'] ?? '',
      brand: json['brand'] ?? '',
      unit: json['unit'] ?? '',
      rate: (double.parse(json['rate']) ?? 0).toDouble(),
      qty: (double.parse(json['qty'].toString())),
      gst: (double.parse(json['gst']) ?? 0).toDouble(),
    );
  }

  double get amount => rate * qty;
  double get gstAmount => amount * gst / 100;
  double get netAmount => amount + gstAmount;
}
