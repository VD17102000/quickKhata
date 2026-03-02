import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../controllers/sale_controller.dart';
import '../../controllers/menu_controller.dart';
import '../../theme/app_theme.dart';
import '../../models/menu_item_model.dart';
import '../../widgets/common_widgets.dart';

class NewSaleScreen extends StatelessWidget {
  const NewSaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saleCtrl = Get.find<SaleController>();
    final menuCtrl = Get.find<MenuItemController>();
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: Get.back,
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.sp),
        ),
        title: Text('New Sale',
            style: GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        actions: [
          Obx(() => saleCtrl.cart.isNotEmpty
              ? TextButton(
                  onPressed: saleCtrl.clearCart,
                  child: Text('Clear', style: GoogleFonts.poppins(color: AppColors.error, fontWeight: FontWeight.w500)),
                )
              : const SizedBox()),
        ],
      ),
      body: isWide ? _WideLayout(saleCtrl: saleCtrl, menuCtrl: menuCtrl) : _NarrowLayout(saleCtrl: saleCtrl, menuCtrl: menuCtrl),
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  final SaleController saleCtrl;
  final MenuItemController menuCtrl;

  const _NarrowLayout({required this.saleCtrl, required this.menuCtrl});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MenuItemsSection(menuCtrl: menuCtrl, saleCtrl: saleCtrl),
                SizedBox(height: 20.h),
                _CartSection(saleCtrl: saleCtrl),
                SizedBox(height: 20.h),
                _PaymentSection(saleCtrl: saleCtrl),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
        _BottomBar(saleCtrl: saleCtrl),
      ],
    );
  }
}

class _WideLayout extends StatelessWidget {
  final SaleController saleCtrl;
  final MenuItemController menuCtrl;

  const _WideLayout({required this.saleCtrl, required this.menuCtrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: _MenuItemsSection(menuCtrl: menuCtrl, saleCtrl: saleCtrl),
          ),
        ),
        Container(width: 1, color: Colors.grey.shade200),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    children: [
                      _CartSection(saleCtrl: saleCtrl),
                      SizedBox(height: 20.h),
                      _PaymentSection(saleCtrl: saleCtrl),
                    ],
                  ),
                ),
              ),
              _BottomBar(saleCtrl: saleCtrl),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuItemsSection extends StatelessWidget {
  final MenuItemController menuCtrl;
  final SaleController saleCtrl;
  final _searchController = TextEditingController();

  _MenuItemsSection({required this.menuCtrl, required this.saleCtrl});

  @override
  Widget build(BuildContext context) {
    final categories = menuCtrl.activeItems.map((i) => i.category ?? 'Other').toSet().toList();

    return Obx(() {
      if (menuCtrl.isLoading.value) return const Center(child: CircularProgressIndicator());
      if (menuCtrl.activeItems.isEmpty) {
        return EmptyState(
          icon: Icons.menu_book_rounded,
          title: 'No Menu Items',
          subtitle: 'Add items in Settings first',
          actionText: 'Go to Settings',
          onAction: () => Get.back(),
        );
      }

      // Group by category
      final grouped = <String, List<MenuItem>>{};
      for (var item in menuCtrl.activeItems) {
        final cat = item.category ?? 'Other';
        grouped.putIfAbsent(cat, () => []).add(item);
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Menu Items', style: GoogleFonts.poppins(fontSize: 16.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          SizedBox(height: 12.h),
          ...grouped.entries.map((entry) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(entry.key, style: GoogleFonts.poppins(fontSize: 12.sp, fontWeight: FontWeight.w600, color: AppColors.secondary)),
              ),
              SizedBox(height: 8.h),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 160.w,
                  mainAxisSpacing: 10.h,
                  crossAxisSpacing: 10.w,
                  childAspectRatio: 1.2,
                ),
                itemCount: entry.value.length,
                itemBuilder: (ctx, i) => _MenuItemTile(item: entry.value[i], saleCtrl: saleCtrl),
              ),
              SizedBox(height: 16.h),
            ],
          )),
        ],
      );
    });
  }
}

class _MenuItemTile extends StatelessWidget {
  final MenuItem item;
  final SaleController saleCtrl;

  const _MenuItemTile({required this.item, required this.saleCtrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final qty = saleCtrl.getQty(item);
      final isInCart = qty > 0;
      return GestureDetector(
        onTap: () => saleCtrl.addToCart(item),
        child: AnimatedContainer(
          duration: 200.ms,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: isInCart ? AppColors.primary.withOpacity(0.06) : Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isInCart ? AppColors.primary : Colors.grey.shade200,
              width: isInCart ? 2 : 1,
            ),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(Icons.fastfood_rounded, size: 16.sp, color: AppColors.primary),
                  ),
                  if (isInCart)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10.r)),
                      child: Text('$qty', style: GoogleFonts.poppins(fontSize: 11.sp, color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: GoogleFonts.poppins(fontSize: 13.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text('₹${item.price.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(fontSize: 14.sp, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ],
              ),
              if (isInCart)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => saleCtrl.removeFromCart(item),
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), shape: BoxShape.circle),
                        child: Icon(Icons.remove_rounded, size: 14.sp, color: AppColors.error),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text('$qty', style: GoogleFonts.poppins(fontSize: 14.sp, fontWeight: FontWeight.w700)),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () => saleCtrl.addToCart(item),
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
                        child: Icon(Icons.add_rounded, size: 14.sp, color: AppColors.success),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _CartSection extends StatelessWidget {
  final SaleController saleCtrl;
  const _CartSection({required this.saleCtrl});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');
    return Obx(() {
      if (saleCtrl.cart.isEmpty) return const SizedBox();
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Bill Preview'),
            SizedBox(height: 12.h),
            ...saleCtrl.cart.map((c) => Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                children: [
                  Expanded(child: Text('${c.menuItem.name}', style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textPrimary))),
                  Text('x${c.qty}', style: GoogleFonts.poppins(fontSize: 13.sp, color: AppColors.textSecondary)),
                  SizedBox(width: 12.w),
                  Text('₹${fmt.format(c.total)}', style: GoogleFonts.poppins(fontSize: 13.sp, fontWeight: FontWeight.w600)),
                ],
              ),
            )),
            Divider(height: 20.h, color: Colors.grey.shade200),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: GoogleFonts.poppins(fontSize: 15.sp, fontWeight: FontWeight.w700)),
                Text('₹${fmt.format(saleCtrl.cartTotal)}',
                    style: GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _PaymentSection extends StatelessWidget {
  final SaleController saleCtrl;
  const _PaymentSection({required this.saleCtrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment Details', style: GoogleFonts.poppins(fontSize: 16.sp, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          SizedBox(height: 12.h),
          Text('Payment Method', style: GoogleFonts.poppins(fontSize: 13.sp, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
          SizedBox(height: 8.h),
          Obx(() => Row(
            children: [
              Expanded(child: _PaymentOption(label: '💵 Cash', value: 'cash', selected: saleCtrl.selectedPayment.value == 'cash', onTap: () => saleCtrl.selectedPayment.value = 'cash')),
              SizedBox(width: 10.w),
              Expanded(child: _PaymentOption(label: '📱 UPI/Online', value: 'online', selected: saleCtrl.selectedPayment.value == 'online', onTap: () => saleCtrl.selectedPayment.value = 'online')),
            ],
          )),
          SizedBox(height: 16.h),
          AppTextField(
            label: 'Customer Phone',
            hint: 'Enter phone number',
            controller: saleCtrl.customerPhone,
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone_rounded,
            optional: true,
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String label, value;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOption({required this.label, required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: selected ? AppColors.primary : Colors.grey.shade200),
        ),
        child: Center(
          child: Text(label, style: GoogleFonts.poppins(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          )),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final SaleController saleCtrl;
  const _BottomBar({required this.saleCtrl});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');
    return Obx(() => Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, -4))],
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Row(
        children: [
          if (saleCtrl.cartTotal > 0) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${saleCtrl.itemCount} items', style: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.textSecondary)),
                Text('₹${fmt.format(saleCtrl.cartTotal)}',
                    style: GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.w800, color: AppColors.primary)),
              ],
            ),
            SizedBox(width: 16.w),
          ],
          Expanded(
            child: AppButton(
              text: 'Save Sale',
              icon: Icons.check_circle_rounded,
              onTap: saleCtrl.saveSale,
              isLoading: saleCtrl.isLoading.value,
              width: double.infinity,
            ),
          ),
        ],
      ),
    ));
  }
}
