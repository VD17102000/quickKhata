import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/menu_item_model.dart';
import '../utils/database_service.dart';

class MenuItemController extends GetxController {
  final menuItems = <MenuItem>[].obs;
  final activeItems = <MenuItem>[].obs;
  final isLoading = false.obs;

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final categoryController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    loadMenuItems();
  }

  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    categoryController.dispose();
    super.onClose();
  }

  Future<void> loadMenuItems() async {
    isLoading.value = true;
    try {
      menuItems.value = await DatabaseService.instance.getMenuItems();
      activeItems.value = menuItems.where((i) => i.isActive).toList();
    } finally {
      isLoading.value = false;
    }
  }

  void clearForm() {
    nameController.clear();
    priceController.clear();
    categoryController.clear();
  }

  void prefillForm(MenuItem item) {
    nameController.text = item.name;
    priceController.text = item.price.toString();
    categoryController.text = item.category ?? '';
  }

  Future<void> saveMenuItem({int? existingId}) async {
    if (!formKey.currentState!.validate()) return;

    final item = existingId != null
        ? menuItems.firstWhere((i) => i.id == existingId)
        : MenuItem(
            name: nameController.text.trim(),
            price: double.parse(priceController.text),
          );

    if (existingId != null) {
      item.name = nameController.text.trim();
      item.price = double.parse(priceController.text);
      item.category = categoryController.text.trim().isEmpty ? null : categoryController.text.trim();
    } else {
      item.category = categoryController.text.trim().isEmpty ? null : categoryController.text.trim();
    }

    await DatabaseService.instance.saveMenuItem(item);
    await loadMenuItems();
    clearForm();
    Get.back();
    Get.snackbar('Success', existingId != null ? 'Item updated!' : 'Item added!');
  }

  Future<void> toggleActive(MenuItem item) async {
    item.isActive = !item.isActive;
    await DatabaseService.instance.saveMenuItem(item);
    await loadMenuItems();
  }

  Future<void> deleteMenuItem(int id) async {
    await DatabaseService.instance.deleteMenuItem(id);
    await loadMenuItems();
    Get.snackbar('Deleted', 'Menu item removed');
  }
}
