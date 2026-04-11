class SystemSettings {
  bool autoReorder;
  bool allowNegativeStock;
  bool damageApprovalRequired;
  bool enableAuditLog;
  bool autoPrintOnSave;
  bool isCloudEnabled;

  SystemSettings({
    required this.autoReorder,
    required this.allowNegativeStock,
    required this.damageApprovalRequired,
    required this.enableAuditLog,
    required this.autoPrintOnSave,
    required this.isCloudEnabled,
  });

  factory SystemSettings.fromJson(Map<String, dynamic> json) {
    return SystemSettings(
      autoReorder: json['auto_reorder'] ?? true,
      allowNegativeStock: json['allow_negative_stock'] ?? false,
      damageApprovalRequired: json['damage_approval_required'] ?? true,
      enableAuditLog: json['enable_audit_log'] ?? true,
      autoPrintOnSave: json['auto_print_on_save'] ?? false,
      isCloudEnabled: json['is_cloud_enabled'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'auto_reorder': autoReorder,
      'allow_negative_stock': allowNegativeStock,
      'damage_approval_required': damageApprovalRequired,
      'enable_audit_log': enableAuditLog,
      'auto_print_on_save': autoPrintOnSave,
      'is_cloud_enabled': isCloudEnabled
    };
  }
}
