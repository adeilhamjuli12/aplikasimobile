import 'package:get/get.dart';

import '../modules/auth/auth_controller.dart';
import '../modules/auth/login_view.dart';
import '../modules/home/main_nav_view.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: '/login',
      page: () => const LoginView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
      }),
    ),
    GetPage(
      name: '/home',
      page: () => const MainNavView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AuthController());
      }),
    ),
  ];
}
