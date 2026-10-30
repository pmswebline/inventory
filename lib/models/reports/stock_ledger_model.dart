class StockLedgerModel {
  final int id;
  final DateTime txnDate;
  final String itemCode;
  final String itemName;
  final String brand;
  final String unit;
  final String txnType;
  final String refNo;
  final double qtyIn;
  final double qtyOut;
  final double netQty;
  final double runningBalance;

  StockLedgerModel({
    required this.id,
    required this.txnDate,
    required this.itemCode,
    required this.itemName,
    required this.brand,
    required this.unit,
    required this.txnType,
    required this.refNo,
    required this.qtyIn,
    required this.qtyOut,
    required this.netQty,
    required this.runningBalance,
  });

  factory StockLedgerModel.fromJson(Map<String, dynamic> j) {
    return StockLedgerModel(
      id: int.tryParse(j['id'].toString()) ?? 0,
      txnDate: DateTime.tryParse(j['txn_date'].toString()) ?? DateTime.now(),
      itemCode: (j['item_code'] ?? '').toString(),
      itemName: (j['item_name'] ?? '').toString(),
      brand: (j['brand'] ?? '').toString(),
      unit: (j['unit'] ?? '').toString(),
      txnType: (j['txn_type'] ?? '').toString(),
      refNo: (j['ref_no'] ?? '').toString(),
      qtyIn: double.tryParse(j['qty_in'].toString()) ?? 0,
      qtyOut: double.tryParse(j['qty_out'].toString()) ?? 0,
      netQty: double.tryParse(j['net_qty'].toString()) ?? 0,
      runningBalance: double.tryParse(j['running_balance'].toString()) ?? 0,
    );
  }
}