import 'package:get/get.dart';

import '../bindings/seller_dashboard_binding.dart';
import '../bindings/seller_store_form_binding.dart';
import '../bindings/seller_product_list_binding.dart';
import '../bindings/seller_product_form_binding.dart';
import '../bindings/seller_order_list_binding.dart';
import '../../presentation/views/splash/splash_view.dart';
import '../../presentation/views/login/login_view.dart';
import '../../presentation/views/register/register_view.dart';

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
import '../../modules/chat/controllers/chat_controller.dart';
import '../../modules/chat/views/chat_list_view.dart';
import '../../modules/chat/views/chat_room_view.dart';

import '../../presentation/views/seller/seller_dashboard_view.dart';
import '../../presentation/views/seller/seller_store_form_view.dart';
import '../../presentation/views/seller/seller_product_list_view.dart';
import '../../presentation/views/seller/seller_product_form_view.dart';
import '../../presentation/views/seller/seller_order_list_view.dart';
import '../bindings/notification_binding.dart';
import '../../presentation/views/notifications/notification_view.dart';

import '../../modules/profile/controllers/profile_controller.dart';
import '../../modules/profile/views/profile_view.dart';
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
      binding: BindingsBuilder(() {
        Get.lazyPut(() => StoreListController());

        if (!Get.isRegistered<CartController>()) {
          Get.put(CartController(), permanent: true);
        }

        if (!Get.isRegistered<OrdersController>()) {
          Get.put(OrdersController(), permanent: true);
        }
      }),
    ),
    GetPage(
      name: AppRoutes.storeDetail,
      page: () => const StoreDetailView(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => StoreDetailController()),
      ),
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ProductController())),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CartController>(() => CartController(), fenix: true);
      }),
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => CheckoutController())),
    ),
    GetPage(
      name: AppRoutes.chats,
      page: () => const ChatListView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ChatListController())),
    ),
    GetPage(
      name: AppRoutes.chatRoom,
      page: () => const ChatRoomView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ChatRoomController())),
    ),
    GetPage(
      name: AppRoutes.sellerDashboard,
      page: () => const SellerDashboardView(),
      binding: SellerDashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.sellerStoreForm,
      page: () => const SellerStoreFormView(),
      binding: SellerStoreFormBinding(),
    ),
    GetPage(
      name: AppRoutes.sellerProducts,
      page: () => const SellerProductListView(),
      binding: SellerProductListBinding(),
    ),
    GetPage(
      name: AppRoutes.sellerProductForm,
      page: () => const SellerProductFormView(),
      binding: SellerProductFormBinding(),
    ),
    GetPage(
      name: AppRoutes.sellerOrders,
      page: () => const SellerOrderListView(),
      binding: SellerOrderListBinding(),
    ),
    GetPage(name: AppRoutes.orders, page: () => const OrdersView()),
    GetPage(name: AppRoutes.orderDetail, page: () => const OrderDetailView()),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ProfileController>(() => ProfileController());
      }),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
    ),
  ];
}
