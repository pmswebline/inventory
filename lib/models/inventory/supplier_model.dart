class Supplier {
  final int id;
  final String supplierCode;
  final String supplierName;
  final String address;
  final String phone;
  final String? taxIdNumber;
  final String? taxIdType;
  final String? taxCountryCode;

  Supplier({
    required this.id,
    required this.supplierCode,
    required this.supplierName,
    required this.address,
    required this.phone,
    this.taxIdNumber,
    this.taxIdType,
    this.taxCountryCode,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      supplierCode: json['supplier_code'] ?? '',
      supplierName: json['supplier_name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      taxIdNumber: json['tax_id_number'],
      taxIdType: json['tax_id_type'],
      taxCountryCode: json['tax_country_code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supplier_code': supplierCode,
      'supplier_name': supplierName,
      'address': address,
      'phone': phone,
      'tax_id_number': taxIdNumber,
      'tax_id_type': taxIdType,
      'tax_country_code': taxCountryCode,
    };
  }
}
