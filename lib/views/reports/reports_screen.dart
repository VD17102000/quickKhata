import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/reports_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/sale_model.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ReportsController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(onPressed: Get.back, icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.sp)),
        title: Text('Reports & Export', style: GoogleFonts.poppins(fontSize: 18.sp, fontWeight: FontWeight.w700)),
        actions: [
          Obx(() => ctrl.isLoading.value
              ? Padding(padding: EdgeInsets.all(16.w), child: SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)))
              : IconButton(onPressed: ctrl.loadSales, icon: Icon(Icons.refresh_rounded, color: AppColors.primary))),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width > 700 ? 700 : double.infinity),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Range
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.date_range_rounded, color: AppColors.primary, size: 20.sp),
                        SizedBox(width: 8.w),
                        Text('Date Range', style: GoogleFonts.poppins(fontSize: 15.sp, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      children: [
                        Expanded(child: Obx(() => _DatePicker(label: 'From', date: ctrl.fromDate.value, onTap: () => ctrl.selectFromDate(context)))),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 12.w), child: Text('→', style: GoogleFonts.poppins(fontSize: 18.sp, color: AppColors.textSecondary))),
                        Expanded(child: Obx(() => _DatePicker(label: 'To', date: ctrl.toDate.value, onTap: () => ctrl.selectToDate(context)))),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    // Quick filters
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _QuickFilter(label: 'Today', onTap: () {
                            ctrl.fromDate.value = DateTime.now();
                            ctrl.toDate.value = DateTime.now();
                            ctrl.loadSales();
                          }),
                          SizedBox(width: 8.w),
                          _QuickFilter(label: 'This Week', onTap: () {
                            ctrl.fromDate.value = DateTime.now().subtract(const Duration(days: 7));
                            ctrl.toDate.value = DateTime.now();
                            ctrl.loadSales();
                          }),
                          SizedBox(width: 8.w),
                          _QuickFilter(label: 'This Month', onTap: () {
                            final now = DateTime.now();
                            ctrl.fromDate.value = DateTime(now.year, now.month, 1);
                            ctrl.toDate.value = DateTime.now();
                            ctrl.loadSales();
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Summary Cards
              Obx(() {
                final fmt = NumberFormat('#,##0.00');
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: MediaQuery.of(context).size.width > 500 ? 4 : 2,
                  mainAxisSpacing: 10.h,
                  crossAxisSpacing: 10.w,
                  childAspectRatio: 1.4,
                  children: [
                    StatCard(label: 'Total Sales', value: '₹${fmt.format(ctrl.totalSales)}', icon: Icons.currency_rupee_rounded, gradient: AppColors.cardGradient1),
                    StatCard(label: 'Orders', value: '${ctrl.sales.length}', icon: Icons.receipt_rounded, gradient: AppColors.cardGradient2),
                    StatCard(label: 'Cash', value: '₹${fmt.format(ctrl.cashSales)}', icon: Icons.payments_rounded, gradient: AppColors.cardGradient3),
                    StatCard(label: 'Online', value: '₹${fmt.format(ctrl.onlineSales)}', icon: Icons.phone_android_rounded, gradient: AppColors.cardGradient4),
                  ],
                );
              }),
              SizedBox(height: 16.h),

              // Export Section
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Export Report', style: GoogleFonts.poppins(fontSize: 15.sp, fontWeight: FontWeight.w600)),
                    SizedBox(height: 12.h),
                    AppButton(
                      text: 'Export as PDF',
                      icon: Icons.picture_as_pdf_rounded,
                      onTap: ctrl.exportPDF,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Sale List
              SectionHeader(title: 'Transaction History'),
              SizedBox(height: 12.h),
              Obx(() {
                if (ctrl.isLoading.value) return const Center(child: CircularProgressIndicator());
                if (ctrl.sales.isEmpty) {
                  return EmptyState(icon: Icons.receipt_long_rounded, title: 'No Transactions', subtitle: 'No sales found in this date range');
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ctrl.sales.length,
                  itemBuilder: (ctx, i) => _TransactionRow(sale: ctrl.sales[i]),
                );
              }),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePicker extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DatePicker({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(10.r),
          color: AppColors.background,
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 14.sp, color: AppColors.primary),
            SizedBox(width: 6.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.poppins(fontSize: 10.sp, color: AppColors.textLight)),
                Text(DateFormat('dd MMM yy').format(date), style: GoogleFonts.poppins(fontSize: 13.sp, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickFilter extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickFilter({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Text(label, style: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final Sale sale;
  const _TransactionRow({required this.sale});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');
    final isOnline = sale.paymentMethod == 'online';
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: (isOnline ? AppColors.onlineColor : AppColors.cashColor).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(isOnline ? Icons.phone_android_rounded : Icons.payments_rounded,
                color: isOnline ? AppColors.onlineColor : AppColors.cashColor, size: 16.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('dd MMM yyyy, hh:mm a').format(sale.createdAt),
                    style: GoogleFonts.poppins(fontSize: 12.sp, color: AppColors.textSecondary)),
                if (sale.customerPhone != null)
                  Text(sale.customerPhone!, style: GoogleFonts.poppins(fontSize: 11.sp, color: AppColors.textLight)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₹${fmt.format(sale.totalAmount)}',
                  style: GoogleFonts.poppins(fontSize: 15.sp, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: (isOnline ? AppColors.onlineColor : AppColors.cashColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(isOnline ? 'Online' : 'Cash',
                    style: GoogleFonts.poppins(fontSize: 10.sp, fontWeight: FontWeight.w600,
                        color: isOnline ? AppColors.onlineColor : AppColors.cashColor)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
