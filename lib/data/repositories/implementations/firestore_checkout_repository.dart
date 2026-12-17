
import '../../models/checkout_model.dart';
import '../../providers/remote/firestore_provider.dart';
import '../checkout_repository.dart';

class FirestoreCheckoutRepository implements CheckoutRepository {
  final FirestoreProvider _provider;

  FirestoreCheckoutRepository({
    FirestoreProvider? provider,
  }) : _provider = provider ?? FirestoreProvider();

  static const String _collection = 'checkouts';

  @override
  Future<CheckoutModel?> getCheckoutById(String checkoutId) async {
    final snapshot = await _provider
        .document('$_collection/$checkoutId')
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return CheckoutModel.fromJson({
      ...snapshot.data()!,
      'id': snapshot.id,
    });
  }

  @override
  Future<List<CheckoutModel>> getCheckoutsByBuyer(String buyerId) async {
    final snapshot = await _provider
        .collection(_collection)
        .where('buyerId', isEqualTo: buyerId)
        .get();

    return snapshot.docs.map((doc) {
      return CheckoutModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  @override
  Future<void> createCheckout(CheckoutModel checkout) async {
    await _provider
        .document('$_collection/${checkout.id}')
        .set(checkout.toJson());
  }

  @override
  Future<void> updatePaymentStatus({
    required String checkoutId,
    required String paymentStatus,
  }) async {
    await _provider
        .document('$_collection/$checkoutId')
        .update({
      'paymentStatus': paymentStatus,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> updateCheckout(CheckoutModel checkout) async {
    await _provider
        .document('$_collection/${checkout.id}')
        .update(checkout.toJson());
  }
}
