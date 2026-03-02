import 'package:get/get.dart';
import 'package:quickkhata/splashScreen.dart';
import '../views/setup/setup_screen.dart';
import '../views/dashboard/dashboard_screen.dart';
import '../views/sales/new_sale_screen.dart';
import '../views/settings/settings_screen.dart';
import '../views/reports/reports_screen.dart';
import '../controllers/setup_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/menu_controller.dart';
import '../controllers/sale_controller.dart';
import '../controllers/reports_controller.dart';

abstract class AppRoutes {
  static const String splash = '/';
  static const String setup = '/setup';
  static const String dashboard = '/dashboard';
  static const String newSale = '/new-sale';
  static const String settings = '/settings';
  static const String reports = '/reports';
}

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.setup,
      page: () => const SetupScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SetupController());
      }),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DashboardController());
        Get.lazyPut(() => MenuItemController());
      }),
    ),
    GetPage(
      name: AppRoutes.newSale,
      page: () => const NewSaleScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SaleController());
        Get.lazyPut(() => MenuItemController());
      }),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SetupController());
        Get.lazyPut(() => MenuItemController());
      }),
    ),
    GetPage(
      name: AppRoutes.reports,
      page: () => const ReportsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ReportsController());
      }),
    ),
  ];
}
