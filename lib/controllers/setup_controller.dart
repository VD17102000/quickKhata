import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/restaurant_model.dart';
import '../utils/database_service.dart';
import '../utils/app_routes.dart';

class SetupController extends GetxController {
  final nameController = TextEditingController();
  final ownerController = TextEditingController();
  final phoneController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final _box = GetStorage();
  final isLoading = false.obs;
  final Rx<Restaurant?> restaurant = Rx<Restaurant?>(null);

  @override
  void onInit() {
    super.onInit();
    loadRestaurant();
  }

  @override
  void onClose() {
    nameController.dispose();
    ownerController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void loadRestaurant() {
    restaurant.value = DatabaseService.instance.getRestaurant();
    if (restaurant.value != null) {
      nameController.text = restaurant.value!.name;
      ownerController.text = restaurant.value!.ownerName ?? '';
      phoneController.text = restaurant.value!.phone ?? '';
    }
  }

  Future<void> saveRestaurant() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      final rest =
          restaurant.value ?? Restaurant(name: nameController.text.trim());
      rest.name = nameController.text.trim();
      rest.ownerName = ownerController.text.trim().isEmpty
          ? null
          : ownerController.text.trim();
      rest.phone = phoneController.text.trim().isEmpty
          ? null
          : phoneController.text.trim();

      await DatabaseService.instance.saveRestaurant(rest);
      _box.write('setup_done', true);
      _box.write('restaurant_name', rest.name);

      Get.offAllNamed(AppRoutes.dashboard);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  static bool get isSetupDone => GetStorage().read('setup_done') ?? false;
  static String get restaurantName =>
      GetStorage().read('restaurant_name') ?? 'QuickKhata';
}
