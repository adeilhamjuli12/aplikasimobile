import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'core/app_theme.dart';
import 'data/services/api_service.dart';
import 'modules/auth/auth_controller.dart';
import 'modules/auth/login_view.dart';
import 'modules/home/main_nav_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  Get.put(ApiService(), permanent: true);
  Get.lazyPut<AuthController>(() => AuthController(), fenix: true);

  final box = GetStorage();
  final hasToken = box.read('token') != null;

  runApp(
    GetMaterialApp(
      title: 'SIBRAND Mobile',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      locale: const Locale('id', 'ID'),

      supportedLocales: const [Locale('en', 'US'), Locale('id', 'ID')],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: hasToken ? const MainNavView() : const LoginView(),

      getPages: [
        GetPage(name: '/login', page: () => const LoginView()),
        GetPage(name: '/home', page: () => const MainNavView()),
      ],
    ),
  );
}
