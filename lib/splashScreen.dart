import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_routes.dart';
import '../../controllers/setup_controller.dart';
import '../../utils/database_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200));
    _progressController.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2600));
    Get.offAllNamed(
      SetupController.isSetupDone ? AppRoutes.dashboard : AppRoutes.setup,
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3A5F), Color(0xFF16294A), Color(0xFF0D1B30)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Decorative circles in background
            Positioned(
              top: -80.h,
              right: -60.w,
              child: Container(
                width: 280.w,
                height: 280.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.08),
                ),
              ).animate().scale(duration: 1200.ms, curve: Curves.easeOut),
            ),
            Positioned(
              bottom: -100.h,
              left: -80.w,
              child: Container(
                width: 320.w,
                height: 320.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.05),
                ),
              ).animate().scale(
                  delay: 200.ms, duration: 1200.ms, curve: Curves.easeOut),
            ),
            Positioned(
              top: 200.h,
              left: -40.w,
              child: Container(
                width: 160.w,
                height: 160.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.03),
                ),
              ),
            ),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo container with glow
                  Center(
                    child: Image.asset(
                      'assets/quickkhata.png',
                      width: 200.sp,
                      height: 200.sp,
                    ),
                  ).animate().fadeIn(duration: 600.ms).scale(
                      begin: const Offset(0.5, 0.5),
                      duration: 700.ms,
                      curve: Curves.elasticOut),

                  // Brand name
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Quick',
                          style: GoogleFonts.poppins(
                            fontSize: 38.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        TextSpan(
                          text: 'Khata',
                          style: GoogleFonts.poppins(
                            fontSize: 38.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(
                      begin: 0.3,
                      delay: 400.ms,
                      duration: 600.ms,
                      curve: Curves.easeOut),

                  SizedBox(height: 8.h),

                  Text(
                    'Manage Your Sales',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: Colors.white.withOpacity(0.55),
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ).animate().fadeIn(delay: 600.ms, duration: 600.ms),

                  SizedBox(height: 64.h),

                  // Feature pills
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _FeaturePill(
                          icon: Icons.bolt_rounded, label: 'Fast', delay: 800),
                      SizedBox(width: 10.w),
                      _FeaturePill(
                          icon: Icons.wifi_off_rounded,
                          label: 'Offline',
                          delay: 950),
                      SizedBox(width: 10.w),
                      _FeaturePill(
                          icon: Icons.lock_rounded,
                          label: 'Secure',
                          delay: 1100),
                    ],
                  ),

                  SizedBox(height: 60.h),

                  // Progress bar
                  SizedBox(
                    width: 160.w,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: AnimatedBuilder(
                            animation: _progressController,
                            builder: (ctx, _) => LinearProgressIndicator(
                              value: _progressController.value,
                              backgroundColor: Colors.white.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary),
                              minHeight: 3.h,
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'Loading...',
                          style: GoogleFonts.poppins(
                            fontSize: 11.sp,
                            color: Colors.white.withOpacity(0.35),
                            letterSpacing: 1.2,
                          ),
                        ).animate().fadeIn(delay: 500.ms),
                      ],
                    ),
                  ).animate().fadeIn(delay: 700.ms),
                ],
              ),
            ),

            // Bottom branding
            Positioned(
              bottom: 32.h,
              left: 0,
              right: 0,
              child: Text(
                'by Vrut Darji',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11.sp,
                  color: Colors.white.withOpacity(0.2),
                  letterSpacing: 1.5,
                ),
              ).animate().fadeIn(delay: 1200.ms),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final int delay;

  const _FeaturePill(
      {required this.icon, required this.label, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: AppColors.primary),
          SizedBox(width: 5.w),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: Colors.white.withOpacity(0.75),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 500.ms)
        .slideY(
            begin: 0.4,
            delay: Duration(milliseconds: delay),
            duration: 500.ms,
            curve: Curves.easeOut);
  }
}
