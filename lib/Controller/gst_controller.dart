/// Indian GST calculation helpers.
///
/// GST rate comes from each product. The tax type is decided by the
/// supplier/seller state and the customer's place-of-supply state:
/// same state => CGST + SGST, different state => IGST.
class GstCalculator {
  static const double defaultGstRate = 18.0;
  static const String defaultSellerState = 'Gujarat';

  static double normalizeRate(dynamic value) {
    final rate = double.tryParse(value?.toString() ?? '');
    if (rate == null || rate < 0 || rate > 100) return defaultGstRate;
    return rate;
  }

  static String normalizeState(String? value) =>
      (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static bool isInterState({
    String? sellerState,
    String? customerState,
  }) {
    final seller = normalizeState(sellerState);
    final customer = normalizeState(customerState);
    if (seller.isEmpty || customer.isEmpty) return false;
    return seller != customer;
  }

  static double taxableAmount({required double amount}) => amount < 0 ? 0 : amount;

  /// GST added on top of a tax-exclusive amount.
  static double totalGst({required double amount, required double gstRate}) {
    final rate = normalizeRate(gstRate);
    final base = taxableAmount(amount: amount);
    if (rate == 0) return 0;
    return base * rate / 100;
  }

  static double cgst({
    required double amount,
    required double gstRate,
    String? sellerState,
    String? customerState,
  }) {
    if (isInterState(sellerState: sellerState, customerState: customerState)) return 0;
    return totalGst(amount: amount, gstRate: gstRate) / 2;
  }

  static double sgst({
    required double amount,
    required double gstRate,
    String? sellerState,
    String? customerState,
  }) {
    if (isInterState(sellerState: sellerState, customerState: customerState)) return 0;
    return totalGst(amount: amount, gstRate: gstRate) / 2;
  }

  static double igst({
    required double amount,
    required double gstRate,
    String? sellerState,
    String? customerState,
  }) {
    if (!isInterState(sellerState: sellerState, customerState: customerState)) return 0;
    return totalGst(amount: amount, gstRate: gstRate);
  }
}
