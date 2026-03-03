import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../controllers/dashboard_controller.dart';
import '../../controllers/setup_controller.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../models/sale_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<DashboardController>();
    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: isWide ? _DesktopLayout(ctrl: ctrl) : _MobileLayout(ctrl: ctrl),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.newSale),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'New Sale',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
        elevation: 4,
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  final DashboardController ctrl;
  const _MobileLayout({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => ctrl.loadTodaySales(),
      color: AppColors.primary,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header()),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverToBoxAdapter(child: _StatsGrid(ctrl: ctrl)),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            sliver: SliverToBoxAdapter(child: _WeeklyChart()),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: "Today's Sales",
                action: 'View Reports',
                onAction: () => Get.toNamed(AppRoutes.reports),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 100.h),
            sliver: Obx(() {
              if (ctrl.isLoading.value) {
                return SliverToBoxAdapter(
                    child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary)));
              }
              if (ctrl.todaySales.isEmpty) {
                return SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.receipt_long_rounded,
                    title: 'No Sales Today',
                    subtitle: 'Start recording sales to see them here',
                    actionText: '+ New Sale',
                    onAction: () => Get.toNamed(AppRoutes.newSale),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _SaleCard(
                          sale: ctrl.todaySales[i],
                          onDelete: () =>
                              ctrl.deleteSale(ctrl.todaySales[i].id))
                      .animate()
                      .fadeIn(delay: (i * 50).ms),
                  childCount: ctrl.todaySales.length,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DesktopLayout extends StatelessWidget {
  final DashboardController ctrl;
  const _DesktopLayout({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sidebar
        Container(
          width: 260.w,
          color: AppColors.secondary,
          child: Column(
            children: [
              SizedBox(height: 24.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Row(
                  children: [
                    Icon(Icons.restaurant_menu_rounded,
                        color: Colors.white, size: 28.sp),
                    SizedBox(width: 10.w),
                    RichText(
                      text: TextSpan(children: [
                        TextSpan(
                            text: 'Quick',
                            style: GoogleFonts.poppins(
                                color: AppColors.primary,
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w800)),
                        TextSpan(
                            text: 'Khata',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32.h),
              _NavItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  selected: true,
                  onTap: () {}),
              _NavItem(
                  icon: Icons.add_circle_rounded,
                  label: 'New Sale',
                  onTap: () => Get.toNamed(AppRoutes.newSale)),
              _NavItem(
                  icon: Icons.bar_chart_rounded,
                  label: 'Reports',
                  onTap: () => Get.toNamed(AppRoutes.reports)),
              _NavItem(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  onTap: () => Get.toNamed(AppRoutes.settings)),
              const Spacer(),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Text(SetupController.restaurantName,
                    style: GoogleFonts.poppins(
                        color: Colors.white54, fontSize: 12.sp)),
              ),
            ],
          ),
        ),
        // Content
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => ctrl.loadTodaySales(),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.all(24.w),
                  sliver: SliverToBoxAdapter(
                      child: _StatsGrid(ctrl: ctrl, crossAxisCount: 4)),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 16.h),
                  sliver: SliverToBoxAdapter(child: _WeeklyChart()),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 4.h),
                  sliver: SliverToBoxAdapter(
                      child: SectionHeader(title: "Today's Sales")),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
                  sliver: Obx(() => ctrl.todaySales.isEmpty
                      ? SliverToBoxAdapter(
                          child: EmptyState(
                              icon: Icons.receipt_long_rounded,
                              title: 'No Sales Today',
                              subtitle: 'Start recording'))
                      : SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) => _SaleCard(
                                sale: ctrl.todaySales[i],
                                onDelete: () =>
                                    ctrl.deleteSale(ctrl.todaySales[i].id)),
                            childCount: ctrl.todaySales.length,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 320.w,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            childAspectRatio: 1.3,
                          ),
                        )),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem(
      {required this.icon,
      required this.label,
      this.selected = false,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected ? AppColors.primary : Colors.white60,
                size: 20.sp),
            SizedBox(width: 12.w),
            Text(label,
                style: GoogleFonts.poppins(
                  color: selected ? Colors.white : Colors.white70,
                  fontSize: 14.sp,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                )),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? '☀️ Good Morning'
        : now.hour < 17
            ? '🌤 Good Afternoon'
            : '🌙 Good Evening';
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting,
                  style: GoogleFonts.poppins(
                      fontSize: 13.sp, color: AppColors.textSecondary)),
              Text(SetupController.restaurantName,
                  style: GoogleFonts.poppins(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => Get.toNamed(AppRoutes.reports),
                icon: const Icon(Icons.bar_chart_rounded),
                color: AppColors.secondary,
              ),
              IconButton(
                onPressed: () => Get.toNamed(AppRoutes.settings),
                icon: const Icon(Icons.settings_rounded),
                color: AppColors.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final DashboardController ctrl;
  final int crossAxisCount;

  const _StatsGrid({required this.ctrl, this.crossAxisCount = 2});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');
    return Obx(() => GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: crossAxisCount == 4 ? 1.5 : 1.3,
          children: [
            StatCard(
              label: 'Total Sales',
              value: '₹${fmt.format(ctrl.todayTotal)}',
              icon: Icons.currency_rupee_rounded,
              gradient: AppColors.cardGradient1,
              subtitle: 'Today',
            ),
            StatCard(
              label: 'Orders',
              value: '${ctrl.todayOrders}',
              icon: Icons.receipt_rounded,
              gradient: AppColors.cardGradient2,
              subtitle: 'Total orders today',
            ),
            StatCard(
              label: 'Cash',
              value: '₹${fmt.format(ctrl.cashSales)}',
              icon: Icons.payments_rounded,
              gradient: AppColors.cardGradient3,
              subtitle: 'Cash collection',
            ),
            StatCard(
              label: 'Online',
              value: '₹${fmt.format(ctrl.onlineSales)}',
              icon: Icons.phone_android_rounded,
              gradient: AppColors.cardGradient4,
              subtitle: 'UPI / Online',
            ),
          ],
        ));
  }
}

class _WeeklyChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<DashboardController>();
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      padding: EdgeInsets.all(16.w),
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
          SectionHeader(title: 'Weekly Overview'),
          SizedBox(height: 16.h),
          SizedBox(
            height: 140.h,
            child: Builder(
              builder: (ctx) {
                final data = ctrl.getWeeklyData();
                final entries = data.entries.toList();
                final maxY = data.values.isEmpty
                    ? 1.0
                    : data.values.reduce((a, b) => a > b ? a : b);
                return BarChart(BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY * 1.2,
                  barGroups: List.generate(
                      entries.length,
                      (i) => BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: entries[i].value,
                                gradient: AppColors.primaryGradient,
                                width: 22.w,
                                borderRadius: BorderRadius.circular(6.r),
                              )
                            ],
                          )),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) => Text(entries[v.toInt()].key,
                          style: GoogleFonts.poppins(
                              fontSize: 11.sp, color: AppColors.textSecondary)),
                    )),
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleCard extends StatelessWidget {
  final Sale sale;
  final VoidCallback onDelete;

  const _SaleCard({required this.sale, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');
    final isOnline = sale.paymentMethod == 'online';
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: (isOnline ? AppColors.onlineColor : AppColors.cashColor)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              isOnline ? Icons.phone_android_rounded : Icons.payments_rounded,
              color: isOnline ? AppColors.onlineColor : AppColors.cashColor,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('₹${fmt.format(sale.totalAmount)}',
                    style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                Text(DateFormat('hh:mm a').format(sale.createdAt),
                    style: GoogleFonts.poppins(
                        fontSize: 11.sp, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: (isOnline ? AppColors.onlineColor : AppColors.cashColor)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              isOnline ? 'Online' : 'Cash',
              style: GoogleFonts.poppins(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: isOnline ? AppColors.onlineColor : AppColors.cashColor,
              ),
            ),
          ),
          SizedBox(width: 4.w),
          IconButton(
            onPressed: () => Get.dialog(AlertDialog(
              title: const Text('Delete Sale?'),
              content: const Text('This cannot be undone.'),
              actions: [
                TextButton(onPressed: Get.back, child: const Text('Cancel')),
                TextButton(
                    onPressed: () {
                      Get.back();
                      onDelete();
                    },
                    child: const Text('Delete',
                        style: TextStyle(color: Colors.red))),
              ],
            )),
            icon: Icon(Icons.delete_outline_rounded,
                color: AppColors.error, size: 18.sp),
          ),
        ],
      ),
    );
  }
}
