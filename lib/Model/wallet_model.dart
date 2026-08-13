/// Wallet transaction — a single credit or debit entry in the
/// user's wallet history.
class WalletTransaction {
  final int id;
  final String type; // "credit" or "debit"
  final double amount;
  final String reason;
  final int? orderId;
  final DateTime createdAt;

  WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.reason,
    this.orderId,
    required this.createdAt,
  });

  bool get isCredit => type.toLowerCase() == "credit";

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] ?? 0,
      type: json['type']?.toString() ?? "credit",
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      reason: json['reason']?.toString() ?? "",
      orderId: json['order_id'] != null
          ? int.tryParse(json['order_id'].toString())
          : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? "") ??
          DateTime.now(),
    );
  }
}

/// Paged wallet transaction response.
class WalletTransactionPage {
  final List<WalletTransaction> transactions;
  final int currentPage;
  final int totalPages;

  WalletTransactionPage({
    required this.transactions,
    required this.currentPage,
    required this.totalPages,
  });

  bool get hasMore => currentPage < totalPages;

  factory WalletTransactionPage.fromJson(Map<String, dynamic> json) {
    final list = (json['transactions'] as List<dynamic>? ?? [])
        .map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
        .toList();
    return WalletTransactionPage(
      transactions: list,
      currentPage: int.tryParse(json['current_page']?.toString() ?? "1") ?? 1,
      totalPages: int.tryParse(json['total_pages']?.toString() ?? "1") ?? 1,
    );
  }
}