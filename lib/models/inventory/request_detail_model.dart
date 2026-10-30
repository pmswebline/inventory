import 'request_item_model.dart';

class RequestDetail {
  final int id;
  final String requestNo;
  final String department;
  final DateTime requestDate;
  final String status;
  final String createdBy;
  final List<RequestItemnew> items;

  RequestDetail({
    required this.id,
    required this.requestNo,
    required this.department,
    required this.requestDate,
    required this.status,
    required this.createdBy,
    required this.items,
  });

  factory RequestDetail.fromJson(Map<String, dynamic> json) {
    return RequestDetail(
      id: json['id'],
      requestNo: json['request_no'],
      department: json['department'],
      requestDate: DateTime.parse(json['request_date']),
      status: json['status'] ?? '',
      createdBy: (json['creator']?['full_name'] as String?)?.trim().isNotEmpty == true
          ? (json['creator']['full_name'] as String).trim()
          : (json['creator']?['username'] as String?) ?? '',
      items: (json['items'] as List)
          .map((e) => RequestItemnew.fromJson(e))
          .toList(),
    );
  }
}
