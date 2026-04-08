class Item {
  final int id;
  final String itemCode;
  final String itemName;
  final String itemGroup;
  final String subCategory;
  final String brand;
  final String unit;
  final double rate;
  final double openingBalance;
  final int minLevel;
  final int maxLevel;
  final bool stockable;
  final int tax;

  Item(
      {required this.id,
      required this.itemCode,
      required this.itemName,
      required this.itemGroup,
      required this.subCategory,
      required this.brand,
      required this.unit,
      required this.rate,
      required this.openingBalance,
      required this.minLevel,
      required this.maxLevel,
      required this.stockable,
      required this.tax});

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      itemCode: json['item_code'],
      itemName: json['item_name'],
      itemGroup: json['item_group'],
      subCategory: json['sub_category'],
      brand: json['brand'],
      unit: json['unit'],
      rate: (double.parse(json['rate'].toString()) ?? 0.0),
      openingBalance: (double.parse(json['opening_balance'].toString()) ?? 0),
      minLevel: json['min_level'] ?? 0,
      maxLevel: json['max_level'] ?? 0,
      stockable: json['stockable'] ?? true,
      tax: json['tax'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_code': itemCode,
      'item_name': itemName,
      'item_group': itemGroup,
      'sub_category': subCategory,
      'brand': brand,
      'unit': unit,
      'rate': rate,
      'tax': tax,
      'opening_balance': openingBalance,
      'min_level': minLevel,
      'max_level': maxLevel,
      'stockable': stockable,
    };
  }
}
