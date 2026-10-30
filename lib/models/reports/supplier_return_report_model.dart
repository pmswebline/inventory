class SupplierReturnReportItem {
  final String returnNo;
  final DateTime? returnDate;
  final String grnNo;
  final String supplier;
  final String itemName;
  final String brand;
  final String itemCode;
  final double qty;
  final double rate;
  final double tax;
  final double amount;
  final double taxAmount;
  final double netAmount;
  final String? remarks;

  SupplierReturnReportItem({
    required this.returnNo,
    required this.returnDate,
    required this.grnNo,
    required this.supplier,
    required this.itemName,
    required this.brand,
    required this.itemCode,
    required this.qty,
    required this.rate,
    required this.tax,
    required this.amount,
    required this.taxAmount,
    required this.netAmount,
    this.remarks,
  });

  factory SupplierReturnReportItem.fromJson(Map<String, dynamic> json) {
    return SupplierReturnReportItem(
      returnNo: json['return_no'] ?? '',
      returnDate: json['return_date'] != null
          ? DateTime.tryParse(json['return_date'].toString())
          : null,
      grnNo: json['grn_no'] ?? '',
      supplier: json['supplier'] ?? '',
      itemName: json['item_name'] ?? '',
      brand: json['brand'] ?? '',
      itemCode: json['item_code'] ?? '',
      qty: double.tryParse(json['qty'].toString()) ?? 0,
      rate: double.tryParse(json['rate'].toString()) ?? 0,
      tax: double.tryParse(json['tax']?.toString() ?? '') ?? 0,
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      taxAmount: double.tryParse(json['tax_amount']?.toString() ?? '') ?? 0,
      netAmount: double.tryParse(json['net_amount']?.toString() ?? '') ??
          (double.tryParse(json['amount'].toString()) ?? 0),
      remarks: json['remarks'],
    );
  }
}
