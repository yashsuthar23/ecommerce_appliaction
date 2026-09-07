/// Type of wallet movement.
enum WalletTxnType { credit, debit }

/// A single wallet transaction (earning or spending points/cash).
///
/// Backend doesn't expose a wallet endpoint yet, so — same pattern as
/// [LocalReviewStore] — this is persisted on-device only via
/// SharedPreferences. Swap `WalletController` internals for real API
/// calls once `/api/wallet` exists; the model/UI shape can stay as-is.
class WalletTxn {
  final String id;
  final WalletTxnType type;
  final double amount;
  final String title;
  final String? note;
  final DateTime date;

  WalletTxn({
    required this.id,
    required this.type,
    required this.amount,
    required this.title,
    this.note,
    required this.date,
  });

  factory WalletTxn.fromJson(Map<String, dynamic> json) {
    return WalletTxn(
      id: json["id"].toString(),
      type: json["type"] == "credit" ? WalletTxnType.credit : WalletTxnType.debit,
      amount: double.tryParse(json["amount"].toString()) ?? 0.0,
      title: json["title"] ?? "",
      note: json["note"],
      date: DateTime.tryParse(json["date"] ?? "") ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type == WalletTxnType.credit ? "credit" : "debit",
        "amount": amount,
        "title": title,
        "note": note,
        "date": date.toIso8601String(),
      };
}
