class StockItem {
  final String name;
  final String brand;
  final String category;
  final String unit;
  final double qty;
  final double reorder;
  final double rate;

  StockItem({
    required this.name,
    required this.brand,
    required this.category,
    required this.unit,
    required this.qty,
    required this.reorder,
    required this.rate,
  });

  factory StockItem.fromJson(Map<String, dynamic> json) {
    return StockItem(
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      category: json['category'] ?? '',
      unit: json['unit'] ?? '',
      qty: (double.parse(json['qty']) ?? 0).toDouble(),
      reorder: (json['reorder'] ?? 0).toDouble(),
      rate: (double.parse(json['rate']) ?? 0).toDouble(),
    );
  }

  double get value => qty * rate;
  bool get isLow => qty <= reorder;
}

class CategoryStock {
  final String category;
  final double value;

  CategoryStock(this.category, this.value);
}