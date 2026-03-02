import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../controllers/setup_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<SetupController>();
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF5F0), Color(0xFFF0F4FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(maxWidth: isWide ? 480 : double.infinity),
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    // Logo & Title
                    Image.asset(
                      'assets/quickkhata.png',
                      width: 100.sp,
                      height: 100.sp,
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .scale(begin: const Offset(0.8, 0.8)),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Quick',
                            style: GoogleFonts.poppins(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          TextSpan(
                            text: 'Khata',
                            style: GoogleFonts.poppins(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    SizedBox(height: 4.h),
                    Text(
                      'Manage Your Sales',
                      style: GoogleFonts.poppins(
                          fontSize: 14.sp, color: AppColors.textSecondary),
                    ).animate().fadeIn(delay: 300.ms),
                    SizedBox(height: 40.h),

                    // Form Card
                    Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Form(
                        key: ctrl.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Setup Your Restaurant',
                              style: GoogleFonts.poppins(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Fill in the details to get started',
                              style: GoogleFonts.poppins(
                                  fontSize: 13.sp,
                                  color: AppColors.textSecondary),
                            ),
                            SizedBox(height: 24.h),
                            AppTextField(
                              label: 'Restaurant Name',
                              hint: 'e.g. Sharma Dhaba',
                              controller: ctrl.nameController,
                              prefixIcon: Icons.store_rounded,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Required'
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            AppTextField(
                              label: 'Owner Name',
                              hint: 'e.g. Ramesh Sharma',
                              controller: ctrl.ownerController,
                              prefixIcon: Icons.person_rounded,
                              optional: true,
                            ),
                            SizedBox(height: 16.h),
                            AppTextField(
                              label: 'Phone Number',
                              hint: 'e.g. 9876543210',
                              controller: ctrl.phoneController,
                              prefixIcon: Icons.phone_rounded,
                              keyboardType: TextInputType.phone,
                              optional: true,
                            ),
                            SizedBox(height: 28.h),
                            Obx(() => AppButton(
                                  text: 'Get Started 🚀',
                                  onTap: ctrl.saveRestaurant,
                                  isLoading: ctrl.isLoading.value,
                                  width: double.infinity,
                                )),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                    SizedBox(height: 20.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FeatureChip(icon: Icons.bolt_rounded, text: 'Fast'),
                        SizedBox(width: 12.w),
                        _FeatureChip(
                            icon: Icons.wifi_off_rounded, text: 'Offline'),
                        SizedBox(width: 12.w),
                        _FeatureChip(icon: Icons.lock_rounded, text: 'Secure'),
                      ],
                    ).animate().fadeIn(delay: 600.ms),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14.sp, color: AppColors.primary),
          SizedBox(width: 4.w),
          Text(text,
              style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
