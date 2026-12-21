import 'package:flutter_test/flutter_test.dart';
import 'package:rupa_banten/data/models/order_model.dart';
import 'package:rupa_banten/data/models/product_model.dart';
import 'package:rupa_banten/data/models/store_model.dart';
import 'package:rupa_banten/data/repositories/order_repository.dart';
import 'package:rupa_banten/data/repositories/product_repository.dart';
import 'package:rupa_banten/data/repositories/store_repository.dart';
import 'package:rupa_banten/presentation/controller/seller_dashboard_controller.dart';

// ---------------------------------------------------------------------------
// Fake repository manual (tanpa mockito/mocktail).
// Hanya method yang dipakai dashboard yang diimplementasikan.
// ---------------------------------------------------------------------------

class FakeStoreRepository implements StoreRepository {
  StoreModel? store;
  Object? error;
  int calls = 0;
  String? lastOwnerId;

  @override
  Future<StoreModel?> getStoreByOwnerId(String ownerId) async {
    calls++;
    lastOwnerId = ownerId;
    if (error != null) throw error!;
    return store;
  }

  @override
  Future<List<StoreModel>> getStores() => throw UnimplementedError();

  @override
  Future<StoreModel?> getStoreById(String storeId) =>
      throw UnimplementedError();

  @override
  Future<void> createStore(StoreModel store) => throw UnimplementedError();

  @override
  Future<void> updateStore(StoreModel store) => throw UnimplementedError();

  @override
  Future<void> deleteStore(String storeId) => throw UnimplementedError();
}

class FakeProductRepository implements ProductRepository {
  List<ProductModel> products = [];
  Object? error;
  int calls = 0;
  String? lastSellerId;

  @override
  Future<List<ProductModel>> getProductsBySeller(String sellerId) async {
    calls++;
    lastSellerId = sellerId;
    if (error != null) throw error!;
    return products;
  }

  @override
  Future<List<ProductModel>> getProducts({
    String? keyword,
    String? categoryId,
    String? storeId,
  }) => throw UnimplementedError();

  @override
  Future<ProductModel?> getProductById(String productId) =>
      throw UnimplementedError();

  @override
  Future<void> createProduct(ProductModel product) =>
      throw UnimplementedError();

  @override
  Future<void> updateProduct(ProductModel product) =>
      throw UnimplementedError();

  @override
  Future<void> deleteProduct(String productId) => throw UnimplementedError();

  @override
  Future<void> updateStock({required String productId, required int stock}) =>
      throw UnimplementedError();
}

class FakeOrderRepository implements OrderRepository {
  List<OrderModel> orders = [];
  Object? error;
  int calls = 0;
  String? lastSellerId;

  @override
  Future<List<OrderModel>> getOrdersBySeller(String sellerId) async {
    calls++;
    lastSellerId = sellerId;
    if (error != null) throw error!;
    return orders;
  }

  @override
  Future<List<OrderModel>> getOrdersByBuyer(String buyerId) =>
      throw UnimplementedError();

  @override
  Future<OrderModel?> getOrderById(String orderId) =>
      throw UnimplementedError();

  @override
  Future<void> createOrder(OrderModel order) => throw UnimplementedError();

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) => throw UnimplementedError();

  @override
  Future<void> cancelOrder(String orderId) => throw UnimplementedError();

  @override
  Future<void> requestCancellation({
    required String orderId,
    required String reason,
  }) => throw UnimplementedError();

  @override
  Future<void> respondToCancellation({
    required String orderId,
    required bool approved,
  }) => throw UnimplementedError();
}

// ---------------------------------------------------------------------------
// Pembuat data uji.
// ---------------------------------------------------------------------------

const String _sellerUid = 'seller-1';

StoreModel _store({String name = 'Toko Banten Jaya'}) {
  return StoreModel(
    id: 'store-1',
    ownerId: _sellerUid,
    name: name,
    address: 'Serang, Banten',
  );
}

ProductModel _product(String id) {
  return ProductModel(
    id: id,
    sellerId: _sellerUid,
    storeId: 'store-1',
    name: 'Produk $id',
    description: 'Deskripsi',
    price: 10000,
    stock: 5,
    imageUrls: const [],
    categoryId: 'kuliner',
  );
}

OrderModel _order(String id, {String status = 'pending', DateTime? createdAt}) {
  return OrderModel(
    checkoutId: 'checkout-$id',
    id: id,
    buyerId: 'buyer-1',
    sellerId: _sellerUid,
    storeId: 'store-1',
    items: const [
      OrderItemModel(
        productId: 'p1',
        productName: 'Kopi Banten',
        price: 25000,
        quantity: 2,
      ),
    ],
    subtotal: 50000,
    total: 50000,
    shippingAddress: 'Jl. Contoh No. 1',
    status: status,
    createdAt: createdAt,
  );
}

void main() {
  late FakeStoreRepository stores;
  late FakeProductRepository products;
  late FakeOrderRepository orders;
  String? uid;

  SellerDashboardController buildController() {
    return SellerDashboardController(
      storeRepository: stores,
      productRepository: products,
      orderRepository: orders,
      currentUidResolver: () => uid,
    );
  }

  setUp(() {
    stores = FakeStoreRepository()..store = _store();
    products = FakeProductRepository();
    orders = FakeOrderRepository();
    uid = _sellerUid;
  });

  group('status awal', () {
    test('dimulai dengan status loading', () {
      final controller = buildController();

      expect(controller.status.value, SellerDashboardStatus.loading);
      expect(controller.store.value, isNull);
    });
  });

  group('sesi dan toko', () {
    test('uid null -> error dan repository tidak dipanggil', () async {
      uid = null;
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.error);
      expect(controller.errorMessage.value, isNotEmpty);
      expect(stores.calls, 0);
      expect(products.calls, 0);
      expect(orders.calls, 0);
    });

    test('uid kosong -> error', () async {
      uid = '';
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.error);
      expect(stores.calls, 0);
    });

    test('toko tidak ada -> noStore dan data nol', () async {
      stores.store = null;
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.noStore);
      expect(controller.store.value, isNull);
      expect(controller.productCount.value, 0);
      expect(controller.pendingOrderCount.value, 0);
      expect(controller.totalOrderCount.value, 0);
      expect(controller.recentOrders, isEmpty);
      expect(products.calls, 0);
      expect(orders.calls, 0);
    });

    test('uid seller diteruskan ke ketiga repository', () async {
      final controller = buildController();

      await controller.loadDashboard();

      expect(stores.lastOwnerId, _sellerUid);
      expect(products.lastSellerId, _sellerUid);
      expect(orders.lastSellerId, _sellerUid);
    });
  });

  group('ready', () {
    test('menghitung produk dan pesanan dengan benar', () async {
      products.products = [_product('a'), _product('b'), _product('c')];
      orders.orders = [
        _order('o1', status: 'pending', createdAt: DateTime(2026, 12, 1)),
        _order('o2', status: 'processing', createdAt: DateTime(2026, 12, 2)),
        _order('o3', status: 'pending', createdAt: DateTime(2026, 12, 3)),
        _order('o4', status: 'cancelled', createdAt: DateTime(2026, 12, 4)),
      ];
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.ready);
      expect(controller.storeName, 'Toko Banten Jaya');
      expect(controller.productCount.value, 3);
      expect(controller.totalOrderCount.value, 4);
      expect(controller.pendingOrderCount.value, 2);
      expect(controller.productsLoadFailed.value, isFalse);
      expect(controller.ordersLoadFailed.value, isFalse);
      expect(controller.isRefreshing.value, isFalse);
    });

    test(
      'status pending dinormalisasi; kode tak dikenal tidak dihitung',
      () async {
        orders.orders = [
          _order('o1', status: 'pending'),
          _order('o2', status: '  Pending '),
          _order('o3', status: 'PENDING'),
          _order('o4', status: 'menunggu'),
          _order('o5', status: ''),
        ];
        final controller = buildController();

        await controller.loadDashboard();

        expect(controller.totalOrderCount.value, 5);
        expect(controller.pendingOrderCount.value, 3);
      },
    );

    test('pesanan terbaru terurut terbaru dulu dan dibatasi 5', () async {
      orders.orders = [
        for (var day = 1; day <= 7; day++)
          _order('o$day', createdAt: DateTime(2026, 12, day)),
      ];
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.totalOrderCount.value, 7);
      expect(controller.recentOrders.map((o) => o.id).toList(), [
        'o7',
        'o6',
        'o5',
        'o4',
        'o3',
      ]);
      expect(
        controller.recentOrders.length,
        SellerDashboardController.recentOrderLimit,
      );
    });

    test('pesanan tanpa tanggal ditempatkan paling akhir', () async {
      orders.orders = [
        _order('tanpa-tanggal'),
        _order('lama', createdAt: DateTime(2026, 11, 1)),
        _order('baru', createdAt: DateTime(2026, 12, 1)),
      ];
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.recentOrders.map((o) => o.id).toList(), [
        'baru',
        'lama',
        'tanpa-tanggal',
      ]);
    });

    test(
      'toko ada tanpa produk dan pesanan -> ready dengan angka nol',
      () async {
        final controller = buildController();

        await controller.loadDashboard();

        expect(controller.status.value, SellerDashboardStatus.ready);
        expect(controller.productCount.value, 0);
        expect(controller.totalOrderCount.value, 0);
        expect(controller.pendingOrderCount.value, 0);
        expect(controller.recentOrders, isEmpty);
        expect(controller.productsLoadFailed.value, isFalse);
        expect(controller.ordersLoadFailed.value, isFalse);
      },
    );
  });

  group('kegagalan sebagian', () {
    test('produk gagal -> tetap ready, flag produk menyala', () async {
      products.error = Exception('produk gagal');
      orders.orders = [_order('o1', createdAt: DateTime(2026, 12, 1))];
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.ready);
      expect(controller.productsLoadFailed.value, isTrue);
      expect(controller.ordersLoadFailed.value, isFalse);
      expect(controller.totalOrderCount.value, 1);
      expect(controller.recentOrders, hasLength(1));
    });

    test('pesanan gagal -> tetap ready, flag pesanan menyala', () async {
      products.products = [_product('a')];
      orders.error = Exception('pesanan gagal');
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.ready);
      expect(controller.ordersLoadFailed.value, isTrue);
      expect(controller.productsLoadFailed.value, isFalse);
      expect(controller.productCount.value, 1);
      expect(controller.totalOrderCount.value, 0);
      expect(controller.pendingOrderCount.value, 0);
      expect(controller.recentOrders, isEmpty);
    });

    test('produk dan pesanan sama-sama gagal -> error', () async {
      products.error = Exception('produk gagal');
      orders.error = Exception('pesanan gagal');
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.error);
      expect(controller.errorMessage.value, isNotEmpty);
    });

    test('pemuatan toko gagal -> error', () async {
      stores.error = Exception('toko gagal');
      final controller = buildController();

      await controller.loadDashboard();

      expect(controller.status.value, SellerDashboardStatus.error);
      expect(controller.errorMessage.value, isNotEmpty);
      expect(controller.isRefreshing.value, isFalse);
    });
  });

  group('refresh dan retry', () {
    test(
      'refresh gagal mempertahankan data lama dan mengisi refreshError',
      () async {
        products.products = [_product('a'), _product('b')];
        orders.orders = [_order('o1', createdAt: DateTime(2026, 12, 1))];
        final controller = buildController();
        await controller.loadDashboard();

        products.error = Exception('offline');
        orders.error = Exception('offline');
        await controller.refreshDashboard();

        expect(controller.status.value, SellerDashboardStatus.ready);
        expect(controller.refreshError.value, isNotNull);
        expect(controller.productCount.value, 2);
        expect(controller.totalOrderCount.value, 1);
        expect(controller.isRefreshing.value, isFalse);
      },
    );

    test(
      'refresh berhasil menghapus refreshError dan memperbarui data',
      () async {
        products.products = [_product('a')];
        final controller = buildController();
        await controller.loadDashboard();

        products.error = Exception('offline');
        orders.error = Exception('offline');
        await controller.refreshDashboard();
        expect(controller.refreshError.value, isNotNull);

        products.error = null;
        orders.error = null;
        products.products = [_product('a'), _product('b'), _product('c')];
        await controller.refreshDashboard();

        expect(controller.status.value, SellerDashboardStatus.ready);
        expect(controller.refreshError.value, isNull);
        expect(controller.productCount.value, 3);
      },
    );

    test('toko hilang saat refresh -> noStore dan data direset', () async {
      products.products = [_product('a')];
      orders.orders = [_order('o1', createdAt: DateTime(2026, 12, 1))];
      final controller = buildController();
      await controller.loadDashboard();
      expect(controller.status.value, SellerDashboardStatus.ready);

      stores.store = null;
      await controller.refreshDashboard();

      expect(controller.status.value, SellerDashboardStatus.noStore);
      expect(controller.store.value, isNull);
      expect(controller.productCount.value, 0);
      expect(controller.totalOrderCount.value, 0);
      expect(controller.recentOrders, isEmpty);
    });

    test('retry dari error berhasil menjadi ready', () async {
      uid = null;
      final controller = buildController();
      await controller.loadDashboard();
      expect(controller.status.value, SellerDashboardStatus.error);

      uid = _sellerUid;
      await controller.retry();

      expect(controller.status.value, SellerDashboardStatus.ready);
      expect(controller.store.value?.id, 'store-1');
    });

    test('pemanggilan bersamaan diabaikan (hanya satu pemuatan)', () async {
      final controller = buildController();

      final first = controller.loadDashboard();
      final second = controller.loadDashboard();
      await Future.wait([first, second]);

      expect(stores.calls, 1);
      expect(products.calls, 1);
      expect(orders.calls, 1);
      expect(controller.status.value, SellerDashboardStatus.ready);
    });
  });
}
