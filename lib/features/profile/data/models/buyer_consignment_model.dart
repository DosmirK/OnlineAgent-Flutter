import '../../domain/entities/buyer_consignment.dart';

class BuyerConsignmentModel {
  final int sellerId;
  final String sellerName;
  final double creditLimit;
  final double currentDebt;
  final double availableCredit;

  const BuyerConsignmentModel({
    required this.sellerId,
    required this.sellerName,
    required this.creditLimit,
    required this.currentDebt,
    required this.availableCredit,
  });

  factory BuyerConsignmentModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return BuyerConsignmentModel(
      sellerId: (json['seller_id'] as num).toInt(),
      sellerName: json['seller_name'] as String? ?? '',
      creditLimit: (json['credit_limit'] as num).toDouble(),
      currentDebt: (json['current_debt'] as num).toDouble(),
      availableCredit: (json['available_credit'] as num).toDouble(),
    );
  }

  BuyerConsignment toEntity() {
    return BuyerConsignment(
      sellerId: sellerId,
      sellerName: sellerName,
      creditLimit: creditLimit,
      currentDebt: currentDebt,
      availableCredit: availableCredit,
    );
  }
}