class BuyerConsignment {
  final int sellerId;
  final String sellerName;
  final double creditLimit;
  final double currentDebt;
  final double availableCredit;

  const BuyerConsignment({
    required this.sellerId,
    required this.sellerName,
    required this.creditLimit,
    required this.currentDebt,
    required this.availableCredit,
  });
}