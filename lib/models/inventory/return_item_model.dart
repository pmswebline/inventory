class ReturnItem {
  final int issueItemId;
  final int itemId;
  int qty;
  double rate;
  String remarks;

  ReturnItem({
    required this.issueItemId,
    required this.itemId,
    required this.qty,
    required this.rate,
    this.remarks = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'issue_item_id': issueItemId,
      'item_id': itemId,
      'qty': qty,
      'rate': rate,
      'remarks': remarks,
    };
  }
}

class ReturnItemReport {
  final String itemName;
  final String brand;
  final double qty;
  final double rate;
  final double tax;
  final double amount;
  final double taxAmount;
  final double netAmount;
  final String remarks;

  ReturnItemReport({
    required this.itemName,
    required this.brand,
    required this.qty,
    required this.rate,
    required this.tax,
    required this.amount,
    required this.taxAmount,
    required this.netAmount,
    this.remarks = '',
  });

  factory ReturnItemReport.fromJson(Map<String, dynamic> json) {
    return ReturnItemReport(
      itemName: json['item_name'] ?? '',
      brand: json['brand'] ?? '',
      qty: double.tryParse(json['qty'].toString()) ?? 0,
      rate: double.tryParse(json['rate'].toString()) ?? 0,
      tax: double.tryParse(json['tax']?.toString() ?? '') ?? 0,
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      taxAmount: double.tryParse(json['tax_amount']?.toString() ?? '') ?? 0,
      netAmount: double.tryParse(json['net_amount']?.toString() ?? '') ??
          (double.tryParse(json['amount'].toString()) ?? 0),
      remarks: json['remarks']?.toString() ?? '',
    );
  }
}
