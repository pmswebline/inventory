import '../inventory/request_item_model.dart';

class RequestReport {
  final int id;
  final String requestNo;
  final DateTime requestDate;
  final String department;
  final String status;
  final double totalQty;
  final double totalAmount;
  final double totalTax;
  final double netAmount;
  final List<RequestItemReport> items;

  RequestReport({
    required this.id,
    required this.requestNo,
    required this.requestDate,
    required this.department,
    required this.status,
    required this.totalQty,
    required this.totalAmount,
    required this.totalTax,
    required this.netAmount,
    required this.items,
  });

  factory RequestReport.fromJson(Map<String, dynamic> json) {
    return RequestReport(
      id: json['id'],
      requestNo: json['request_no'] ?? '',
      requestDate: DateTime.parse(json['request_date']),
      department: json['department'] ?? '',
      status: json['status'] ?? '',
      totalQty: double.parse(json['total_qty'].toString()),
      totalAmount: double.parse(json['total_amount'].toString()),
      totalTax: double.tryParse(json['total_tax'].toString()) ?? 0,
      netAmount: double.tryParse(json['net_amount'].toString()) ??
          (double.tryParse(json['total_amount'].toString()) ?? 0),
      items: (json['items'] as List)
          .map((e) => RequestItemReport.fromJson(e))
          .toList(),
    );
  }
}
