class PrepaymentSettings {
  final bool isEnabled;
  final String? paymentDetails;
  final String? qrCodeUrl;
  final double prepaymentPercent;

  const PrepaymentSettings({
    required this.isEnabled,
    this.paymentDetails,
    this.qrCodeUrl,
    this.prepaymentPercent = 0,
  });

  factory PrepaymentSettings.fromJson(Map<String, dynamic> json) {
    return PrepaymentSettings(
      isEnabled: json['is_enabled'] == true,
      paymentDetails: json['payment_details'] as String?,
      qrCodeUrl: json['qr_code_url'] as String?,
      prepaymentPercent:
          (json['prepayment_percent'] as num?)?.toDouble() ?? 0,
    );
  }
}