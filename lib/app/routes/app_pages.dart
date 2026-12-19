import 'package:get/get.dart';

import '../../presentation/views/splash/splash_view.dart';
import '../../presentation/views/login/login_view.dart';
import '../../presentation/views/register/register_view.dart';
import '../../presentation/views/dummy/dummy_page.dart';
import '../../modules/cart/controllers/cart_controller.dart';
import '../../modules/cart/views/cart_view.dart';
import '../../modules/catalog/controllers/catalog_controller.dart';
import '../../modules/catalog/controllers/store_controller.dart';
import '../../modules/catalog/views/catalog_view.dart';
import '../../modules/catalog/views/store_detail_view.dart';
import '../../modules/catalog/views/store_list_view.dart';
import '../../modules/checkout/controllers/checkout_controller.dart';
import '../../modules/checkout/views/checkout_view.dart';
import '../../modules/orders/controllers/orders_controller.dart';
import '../../modules/orders/views/order_detail_view.dart';
import '../../modules/orders/views/orders_view.dart';
import '../../modules/product/controllers/product_controller.dart';
import '../../modules/product/views/product_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(name: AppRoutes.register, page: () => const RegisterView()),
    

    // Temporary buyer pages for navigation testing.
        // Buyer pages
    GetPage(
      name: AppRoutes.home,
      page: () => const CatalogView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CatalogController());
        Get.put(CartController(), permanent: true);
        Get.put(OrdersController(), permanent: true);
      }),
    ),
    GetPage(
      name: AppRoutes.stores,
      page: () => const StoreListView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => StoreListController())),
    ),
    GetPage(
      name: AppRoutes.storeDetail,
      page: () => const StoreDetailView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => StoreDetailController())),
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ProductController())),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => CheckoutController())),
    ),
    GetPage(
      name: AppRoutes.orders,
      page: () => const OrdersView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OrdersController())),
    ),
    GetPage(name: AppRoutes.orderDetail, page: () => const OrderDetailView()),
    GetPage(name: AppRoutes.profile, page: () => const DummyProfilePage()),
  ];
}
