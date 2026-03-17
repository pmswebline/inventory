class NumberingSetting {
  final String module;
  final DateTime startDate;
  final int startNo;
  final String prefix;
  final String postfix;

  NumberingSetting({
    required this.module,
    required this.startDate,
    required this.startNo,
    required this.prefix,
    required this.postfix,
  });

  factory NumberingSetting.fromJson(Map<String, dynamic> json) {
    return NumberingSetting(
      module: json['module'],
      startDate: DateTime.parse(json['start_date']),
      startNo: json['start_no'],
      prefix: json['prefix'] ?? '',
      postfix: json['postfix'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'module': module,
      'start_date': startDate.toIso8601String().substring(0, 10),
      'start_no': startNo,
      'prefix': prefix,
      'postfix': postfix,
    };
  }
}
