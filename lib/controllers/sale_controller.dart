import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/menu_item_model.dart';
import '../models/sale_model.dart';
import '../utils/database_service.dart';
import '../controllers/dashboard_controller.dart';

class CartItem {
  final MenuItem menuItem;
  int qty;
  CartItem({required this.menuItem, this.qty = 1});
  double get total => menuItem.price * qty;
}

class SaleController extends GetxController {
  final cart = <CartItem>[].obs;
  final selectedPayment = 'cash'.obs;
  final customerPhone = TextEditingController();
  final isLoading = false.obs;

  double get cartTotal => cart.fold(0.0, (sum, item) => sum + item.total);
  int get itemCount => cart.fold(0, (sum, item) => sum + item.qty);

  void addToCart(MenuItem item) {
    final idx = cart.indexWhere((c) => c.menuItem.id == item.id);
    if (idx >= 0) {
      cart[idx].qty++;
      cart.refresh();
    } else {
      cart.add(CartItem(menuItem: item));
    }
  }

  void removeFromCart(MenuItem item) {
    final idx = cart.indexWhere((c) => c.menuItem.id == item.id);
    if (idx >= 0) {
      if (cart[idx].qty > 1) {
        cart[idx].qty--;
        cart.refresh();
      } else {
        cart.removeAt(idx);
      }
    }
  }

  void clearCart() {
    cart.clear();
    customerPhone.clear();
    selectedPayment.value = 'cash';
  }

  int getQty(MenuItem item) {
    final idx = cart.indexWhere((c) => c.menuItem.id == item.id);
    return idx >= 0 ? cart[idx].qty : 0;
  }

  Future<void> saveSale() async {
    if (cart.isEmpty) {
      Get.snackbar('Error', 'Add at least one item',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }
    isLoading.value = true;
    try {
      final saleItems = cart
          .map((c) => SaleItem(
                menuItemId: c.menuItem.id,
                itemName: c.menuItem.name,
                price: c.menuItem.price,
                qty: c.qty,
                total: c.total,
              ))
          .toList();

      final sale = Sale(
        id: '',
        totalAmount: cartTotal,
        paymentMethod: selectedPayment.value,
        customerPhone: customerPhone.text.trim().isEmpty
            ? null
            : customerPhone.text.trim(),
        items: saleItems,
      );

      await DatabaseService.instance.saveSale(sale);

      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadTodaySales();
      }
      clearCart();
      Get.back();
      Get.snackbar(
          'Sale Saved', 'Rs.${cartTotal.toStringAsFixed(2)} recorded!');
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    customerPhone.dispose();
    super.onClose();
  }
}
