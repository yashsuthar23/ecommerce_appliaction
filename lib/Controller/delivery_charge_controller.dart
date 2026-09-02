import '../Model/address_model.dart';

/// Delivery charge must come from the store/courier/shipping service.
///
/// City/district is NOT used to invent a delivery fee. In a real e-commerce
/// checkout the charge can depend on pincode, weight, seller, shipping
/// method, serviceability, COD, free-shipping rules, etc. The backend should
/// return the final charge (delivery_charge/shipping_charge/shipping_cost).
class DeliveryChargeCalculator {
  static double calculate(AddressData? address, {double? backendCharge}) {
    if (backendCharge != null && backendCharge >= 0) return backendCharge;
    final addressCharge = address?.deliveryCharge;
    if (addressCharge != null && addressCharge >= 0) return addressCharge;
    return 0.0;
  }

  static String label(AddressData? address, {double? backendCharge}) {
    final charge = calculate(address, backendCharge: backendCharge);
    if (charge <= 0) return 'FREE';
    return '₹${charge.toStringAsFixed(2)}';
  }
}
