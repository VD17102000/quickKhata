import 'package:get/get.dart';
import '../models/sale_model.dart';
import '../utils/database_service.dart';

class DashboardController extends GetxController {
  final todaySales = <Sale>[].obs;
  final isLoading = true.obs;

  double get todayTotal => todaySales.fold(0.0, (sum, s) => sum + s.totalAmount);
  int get todayOrders => todaySales.length;
  double get cashSales => todaySales
      .where((s) => s.paymentMethod == 'cash')
      .fold(0.0, (sum, s) => sum + s.totalAmount);
  double get onlineSales => todaySales
      .where((s) => s.paymentMethod == 'online')
      .fold(0.0, (sum, s) => sum + s.totalAmount);

  @override
  void onInit() {
    super.onInit();
    loadTodaySales();
  }

  Future<void> loadTodaySales() async {
    isLoading.value = true;
    try {
      todaySales.value = await DatabaseService.instance.getTodaySales();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSale(int id) async {
    await DatabaseService.instance.deleteSale(id);
    await loadTodaySales();
    Get.snackbar('Deleted', 'Sale removed successfully');
  }

  // Last 7 days for chart
  Future<Map<String, double>> getWeeklyData() async {
    final Map<String, double> data = {};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final start = DateTime(date.year, date.month, date.day);
      final end = DateTime(date.year, date.month, date.day, 23, 59, 59);
      final sales = await DatabaseService.instance.getSalesByDateRange(start, end);
      final label = _dayLabel(date);
      data[label] = sales.fold(0.0, (sum, s) => sum + s.totalAmount);
    }
    return data;
  }

  String _dayLabel(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }
}
