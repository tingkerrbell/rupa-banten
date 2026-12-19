import 'package:get/get.dart';

import '../bindings/seller_dashboard_binding.dart';
import '../bindings/seller_store_form_binding.dart';
import '../../presentation/views/splash/splash_view.dart';
import '../../presentation/views/login/login_view.dart';
import '../../presentation/views/register/register_view.dart';
import '../../presentation/views/dummy/dummy_page.dart';
import '../../presentation/views/seller/seller_dashboard_view.dart';
import '../../presentation/views/seller/seller_store_form_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(name: AppRoutes.register, page: () => const RegisterView()),

    // Temporary buyer pages for navigation testing.
    GetPage(name: AppRoutes.home, page: () => const DummyHomePage()),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const DummyProductDetailPage(),
    ),
    GetPage(name: AppRoutes.cart, page: () => const DummyCartPage()),
    GetPage(name: AppRoutes.checkout, page: () => const DummyCheckoutPage()),
    GetPage(name: AppRoutes.orders, page: () => const DummyOrdersPage()),
    GetPage(name: AppRoutes.profile, page: () => const DummyProfilePage()),

    // Temporary seller page for navigation testing.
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
  ];
}
