import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/setup_controller.dart';
import '../../controllers/menu_controller.dart';
import '../../theme/app_theme.dart';
import '../../models/menu_item_model.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
            onPressed: Get.back,
            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.sp)),
        title: Text('Settings',
            style: GoogleFonts.poppins(
                fontSize: 18.sp, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width > 700
                  ? 600
                  : double.infinity),
          child: Column(
            children: [
              _RestaurantSection(),
              SizedBox(height: 20.h),
              _MenuItemsSection(),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestaurantSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<SetupController>();
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10.r)),
                child: Icon(Icons.store_rounded,
                    color: AppColors.primary, size: 20.sp),
              ),
              SizedBox(width: 10.w),
              Text('Restaurant Info',
                  style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
            ],
          ),
          SizedBox(height: 20.h),
          Form(
            key: ctrl.formKey,
            child: Column(
              children: [
                AppTextField(
                  label: 'Restaurant Name',
                  controller: ctrl.nameController,
                  prefixIcon: Icons.store_rounded,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                SizedBox(height: 14.h),
                AppTextField(
                  label: 'Owner Name',
                  controller: ctrl.ownerController,
                  prefixIcon: Icons.person_rounded,
                  optional: true,
                ),
                SizedBox(height: 14.h),
                AppTextField(
                  label: 'Phone Number',
                  controller: ctrl.phoneController,
                  prefixIcon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  optional: true,
                ),
                SizedBox(height: 20.h),
                Obx(() => AppButton(
                      text: 'Update Info',
                      icon: Icons.save_rounded,
                      onTap: ctrl.saveRestaurant,
                      isLoading: ctrl.isLoading.value,
                      width: double.infinity,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<MenuItemController>();
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10.r)),
                    child: Icon(Icons.menu_book_rounded,
                        color: AppColors.accent, size: 20.sp),
                  ),
                  SizedBox(width: 10.w),
                  Text('Menu Items',
                      style: GoogleFonts.poppins(
                          fontSize: 16.sp, fontWeight: FontWeight.w600)),
                ],
              ),
              GestureDetector(
                onTap: () {
                  ctrl.clearForm();
                  _showAddEditDialog(context, ctrl);
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8.r)),
                  child: Row(
                    children: [
                      Icon(Icons.add_rounded, color: Colors.white, size: 16.sp),
                      SizedBox(width: 4.w),
                      Text('Add',
                          style: GoogleFonts.poppins(
                              fontSize: 13.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Obx(() {
            if (ctrl.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (ctrl.menuItems.isEmpty) {
              return EmptyState(
                icon: Icons.fastfood_rounded,
                title: 'No items yet',
                subtitle: 'Add your first menu item',
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ctrl.menuItems.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Colors.grey.shade100),
              itemBuilder: (ctx, i) {
                final item = ctrl.menuItems[i];
                return _MenuItemRow(
                  item: item,
                  onEdit: () {
                    ctrl.prefillForm(item);
                    _showAddEditDialog(context, ctrl, existingId: item.id);
                  },
                  onToggle: () => ctrl.toggleActive(item),
                  onDelete: () => ctrl.deleteMenuItem(item.id),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  // ✅ Fixed: String? instead of int?
  void _showAddEditDialog(
    BuildContext context,
    MenuItemController ctrl, {
    String? existingId,
  }) {
    Get.dialog(Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Form(
          key: ctrl.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(existingId != null ? 'Edit Item' : 'Add Item',
                  style: GoogleFonts.poppins(
                      fontSize: 18.sp, fontWeight: FontWeight.w700)),
              SizedBox(height: 20.h),
              AppTextField(
                label: 'Item Name',
                hint: 'e.g. Dhokla',
                controller: ctrl.nameController,
                prefixIcon: Icons.fastfood_rounded,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 14.h),
              AppTextField(
                label: 'Price (₹)',
                hint: 'e.g. 30',
                controller: ctrl.priceController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.currency_rupee_rounded,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Enter valid price';
                  return null;
                },
              ),
              SizedBox(height: 14.h),
              AppTextField(
                label: 'Category',
                hint: 'e.g. Snacks, Beverages',
                controller: ctrl.categoryController,
                prefixIcon: Icons.category_rounded,
                optional: true,
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Cancel',
                      onTap: Get.back,
                      isOutlined: true,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: AppButton(
                      text: existingId != null ? 'Update' : 'Add',
                      onTap: () => ctrl.saveMenuItem(existingId: existingId),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

class _MenuItemRow extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onEdit, onToggle, onDelete;

  const _MenuItemRow(
      {required this.item,
      required this.onEdit,
      required this.onToggle,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              color: item.isActive
                  ? AppColors.primary.withOpacity(0.1)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Center(
                child: Icon(Icons.fastfood_rounded,
                    size: 18.sp,
                    color: item.isActive ? AppColors.primary : Colors.grey)),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: item.isActive
                            ? AppColors.textPrimary
                            : Colors.grey)),
                Row(
                  children: [
                    Text('₹${item.price.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                    if (item.category != null) ...[
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 6.w, vertical: 1.h),
                        decoration: BoxDecoration(
                            color: AppColors.secondary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(4.r)),
                        child: Text(item.category!,
                            style: GoogleFonts.poppins(
                                fontSize: 10.sp, color: AppColors.secondary)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: item.isActive,
            onChanged: (_) => onToggle(),
            activeColor: AppColors.success,
          ),
          IconButton(
              icon: Icon(Icons.edit_rounded,
                  size: 18.sp, color: AppColors.secondary),
              onPressed: onEdit),
          IconButton(
              icon: Icon(Icons.delete_outline_rounded,
                  size: 18.sp, color: AppColors.error),
              onPressed: onDelete),
        ],
      ),
    );
  }
}
