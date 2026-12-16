import 'package:get/get.dart';

import '../../modules/splash/views/splash_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),
  ];
}