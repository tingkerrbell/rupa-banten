import '../models/checkout_model.dart';

abstract class CheckoutRepository {
  Future<CheckoutModel?> getCheckoutById(String checkoutId);

  Future<List<CheckoutModel>> getCheckoutsByBuyer(String buyerId);

  Future<void> createCheckout(CheckoutModel checkout);

  Future<void> updatePaymentStatus({
    required String checkoutId,
    required String paymentStatus,
  });

  Future<void> updateCheckout(CheckoutModel checkout);
}
