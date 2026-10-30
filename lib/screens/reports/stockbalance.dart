import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../controllers/reports/stock_balance_controller.dart';
import '../../models/reports/stock_item_model.dart';

class StockBalanceScreen extends StatefulWidget {
  const StockBalanceScreen({super.key});

  @override
  State<StockBalanceScreen> createState() => _StockBalanceScreenState();
}

class _StockBalanceScreenState extends State<StockBalanceScreen> {
  // // ---------------- MOCK DATA ----------------
  // List<StockItem> get items => [];

  // // ---------------- CALC ----------------
  // int get totalQty => items.fold(0, (s, e) => s.toInt() + e.qty.toInt());
  // double get totalValue => items.fold(0, (s, e) => s + e.value);
  // int get lowStockCount => items.where((e) => e.isLow).length;

  // // ---------------- GROUP BY CATEGORY ----------------
  // List<_CategoryStock> get categoryData {
  //   final map = <String, double>{};
  //   for (final i in items) {
  //     map[i.category] = (map[i.category] ?? 0) + i.value;
  //   }
  //   return map.entries.map((e) => _CategoryStock(e.key, e.value)).toList();
  // }

  // // ---------------- TOP ITEMS ----------------
  // List<StockItem> get topValueItems {
  //   final sorted = [...items];
  //   sorted.sort((a, b) => b.value.compareTo(a.value));
  //   return sorted.take(5).toList();
  // }

  final ctrl = StockBalanceController();

  @override
  void initState() {
    super.initState();
    ctrl.load();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(title: const Text('Stock Balance')),
      body: AnimatedBuilder(
        animation: ctrl,
        builder: (context, _) {
          if (ctrl.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _kpiRow(context),
                const SizedBox(height: 12),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: _categoryChart(context)),
                      const SizedBox(width: 12),
                      Expanded(child: _topItemsChart(context)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(child: _stockTable(context)),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- KPI ----------------
  Widget _kpiRow(BuildContext context) {
    return Row(
      children: [
        _kpiCard('Total Items', ctrl.items.length.toString(), Icons.inventory,
            Colors.blue),
        const SizedBox(width: 12),
        _kpiCard(
            'Total Qty', ctrl.totalQty.toString(), Icons.numbers, Colors.teal),
        const SizedBox(width: 12),
        _kpiCard('Low Stock', ctrl.lowStockCount.toString(), Icons.warning,
            Colors.red),
        const SizedBox(width: 12),
        _kpiCard('Stock Value', '${ctrl.totalValue.toStringAsFixed(0)}',
            Icons.currency_rupee, Colors.purple),
      ],
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
                backgroundColor: color, child: Icon(icon, color: Colors.white)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text(value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            )
          ],
        ),
      ),
    );
  }

  // ---------------- CATEGORY CHART ----------------
  Widget _categoryChart(BuildContext context) {
    return Card(
      child: SfCircularChart(
        title: const ChartTitle(text: 'Stock Value by Category'),
        legend: const Legend(isVisible: true),
        series: [
          DoughnutSeries<CategoryStock, String>(
            dataSource: ctrl.categoryData,
            xValueMapper: (d, _) => d.category,
            yValueMapper: (d, _) => d.value,
            dataLabelSettings: const DataLabelSettings(isVisible: true),
          )
        ],
      ),
    );
  }

  // ---------------- TOP ITEMS CHART ----------------
  Widget _topItemsChart(BuildContext context) {
    return Card(
      child: SfCartesianChart(
        title: const ChartTitle(text: 'Top Items by Stock Value'),
        primaryXAxis: const CategoryAxis(),
        series: [
          BarSeries<StockItem, String>(
            dataSource: ctrl.topValueItems,
            xValueMapper: (d, _) => d.name,
            yValueMapper: (d, _) => d.value,
            dataLabelSettings: const DataLabelSettings(isVisible: true),
          )
        ],
      ),
    );
  }

  // ---------------- TABLE ----------------
  Widget _stockTable(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return SizedBox(
          height: constraints.maxHeight,
          child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                      Theme.of(context).colorScheme.surfaceContainerHighest),
                  columns: const [
                    DataColumn(label: Text('Item')),
                    DataColumn(label: Text('Brand')),
                    DataColumn(label: Text('Category')),
                    DataColumn(label: Text('Unit')),
                    DataColumn(label: Text('Reorder')),
                    DataColumn(label: Text('Balance')),
                    DataColumn(label: Text('Avg Rate')),
                    DataColumn(label: Text('Value')),
                  ],
                  rows: ctrl.items.map((e) {
                    return DataRow(
                      color: WidgetStateProperty.all(
                        e.isLow
                            ? Colors.red.withOpacity(.08)
                            : Colors.transparent,
                      ),
                      cells: [
                        DataCell(Text(e.name)),
                        DataCell(Text(e.brand)),
                        DataCell(Text(e.category)),
                        DataCell(Text(e.unit)),
                        DataCell(Text(e.reorder.toString())),
                        DataCell(Text(e.qty.toString())),
                        DataCell(Text(e.rate.toStringAsFixed(2))),
                        DataCell(Text(e.value.toStringAsFixed(2))),
                      ],
                    );
                  }).toList(),
                ),
              )));
    });
  }
}

// ---------------- CHART MODEL ----------------
class _CategoryStock {
  final String category;
  final double value;
  _CategoryStock(this.category, this.value);
}
