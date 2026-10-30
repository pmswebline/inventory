class DamageReportModel {
  final int damageId;
  final String damageNo;
  final DateTime date;
  final String user;
  final List<DamageItemModel> items;

  DamageReportModel({
    required this.damageId,
    required this.damageNo,
    required this.date,
    required this.user,
    required this.items,
  });

  factory DamageReportModel.fromJson(Map<String, dynamic> json) {
    return DamageReportModel(
      damageId: json['id'],
      damageNo: json['damage_no'],
      date: DateTime.parse(json['damage_date']),
      user: (json['creator']?['full_name'] as String?)?.trim().isNotEmpty == true
          ? (json['creator']['full_name'] as String).trim()
          : (json['creator']?['username'] as String?) ?? 'Unknown',
      items: (json['items'] as List)
          .map((e) => DamageItemModel.fromJson(e))
          .toList(),
    );
  }
}

class DamageItemModel {
  final String itemName;
  final String brand;
  final String unit;
  final double qty;
  final double rate;
  final double amount;
  final String? remarks;

  DamageItemModel({
    required this.itemName,
    this.brand = '',
    required this.unit,
    required this.qty,
    required this.rate,
    required this.amount,
    this.remarks,
  });

  factory DamageItemModel.fromJson(Map<String, dynamic> json) {
    return DamageItemModel(
      itemName: json['item']['item_name'],
      brand: json['item']?['brand'] ?? json['brand'] ?? '',
      unit: json['item']['unit'],
      qty: double.parse(json['qty'].toString()),
      rate: double.parse(json['rate'].toString()),
      amount: double.parse(json['amount'].toString()),
      remarks: json['remarks'],
    );
  }
}
