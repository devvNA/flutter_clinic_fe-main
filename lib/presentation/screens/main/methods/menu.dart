import 'package:flutter/material.dart';
import 'package:flutter_clinic/domain/entities/user.dart';
import 'package:flutter_clinic/presentation/screens/master/clinic_service/clinic_services_screen.dart';
import 'package:flutter_clinic/presentation/screens/medical_record/medical_records_screen.dart';
import 'package:flutter_clinic/presentation/screens/patient_reservation/patient_reservations_screen.dart';
import 'package:go_router/go_router.dart';

import '../../../misc/clinic_color.dart';
import '../../../misc/clinic_textstyle.dart';
import '../../../misc/spacing.dart';
import '../../master/doctor/doctors_screen.dart';
import '../../master/doctor_schedule/doctor_schedules_screen.dart';
import '../../master/patient/patients_screen.dart';
import '../../transaction/transactions_screen.dart';
import '../services/main_service.dart';

/// Widget menu yang menampilkan grid menu dengan animasi staggered
/// dan responsive layout untuk berbagai ukuran layar
List<Widget> menu({
  required BuildContext context,
  required User? user,
}) =>
    [
      verticalSpace(24),
      Text(
        'Menu',
        style: ClinicTextStyle.h4SemiBold().copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      verticalSpace(14),
      LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          // Adaptive breakpoints
          int crossAxisCount;
          double childAspectRatio;
          double iconSize;
          double fontSize;

          if (width < 360) {
            // Very small phones
            crossAxisCount = 3;
            childAspectRatio = 0.75;
            iconSize = 32;
            fontSize = 11;
          } else if (width < 480) {
            // Small phones
            crossAxisCount = 4;
            childAspectRatio = 0.8;
            iconSize = 36;
            fontSize = 12;
          } else if (width < 600) {
            // Regular phones
            crossAxisCount = 4;
            childAspectRatio = 0.85;
            iconSize = 40;
            fontSize = 12;
          } else if (width < 900) {
            // Tablets
            crossAxisCount = 5;
            childAspectRatio = 0.9;
            iconSize = 48;
            fontSize = 14;
          } else if (width < 1200) {
            // Large tablets
            crossAxisCount = 6;
            childAspectRatio = 0.95;
            iconSize = 52;
            fontSize = 14;
          } else {
            // Desktop
            crossAxisCount = 7;
            childAspectRatio = 1.0;
            iconSize = 56;
            fontSize = 14;
          }

          return _AnimatedMenuGrid(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            iconSize: iconSize,
            fontSize: fontSize,
            user: user,
          );
        },
      ),
      verticalSpace(24),
    ];

/// Grid menu dengan animasi staggered yang dioptimalkan
class _AnimatedMenuGrid extends StatefulWidget {
  final int crossAxisCount;
  final double childAspectRatio;
  final double iconSize;
  final double fontSize;
  final User? user;

  const _AnimatedMenuGrid({
    required this.crossAxisCount,
    required this.childAspectRatio,
    required this.iconSize,
    required this.fontSize,
    required this.user,
  });

  @override
  State<_AnimatedMenuGrid> createState() => _AnimatedMenuGridState();
}

class _AnimatedMenuGridState extends State<_AnimatedMenuGrid>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    final menus = MainService.menus();

    // Create individual controllers for each menu item
    _controllers = List.generate(
      menus.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      ),
    );

    // Start animations with staggered delay
    _startStaggeredAnimations();
  }

  void _startStaggeredAnimations() async {
    for (var i = 0; i < _controllers.length; i++) {
      await Future.delayed(const Duration(milliseconds: 80));
      if (mounted) {
        _controllers[i].forward();
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _handleMenuTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.goNamed(DoctorsScreen.routerName);
        break;
      case 1:
        context.goNamed(PatientsScreen.routerName);
        break;
      case 2:
        context.goNamed(DoctorSchedulesScreen.routerName);
        break;
      case 3:
        context.goNamed(ClinicServicesScreen.routerName);
        break;
      case 4:
        context.goNamed(PatientReservationsScreen.routerName);
        break;
      case 5:
        context.goNamed(MedicalRecordsScreen.routerName);
        break;
      case 6:
        if (widget.user != null && widget.user!.role != 'dokter') {
          context.goNamed(TransactionsScreen.routerName);
        } else {
          _showLockedMenuDialog(context);
        }
        break;
    }
  }

  void _showLockedMenuDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Center(
          child: Text(
            'Menu Terkunci',
            style: ClinicTextStyle.h3SemiBold(),
          ),
        ),
        content: Text(
          'Maaf, akun anda tidak dapat mengakses menu ini!\nTerima kasih',
          style: ClinicTextStyle.h4Regular(),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          SizedBox(
            width: 120,
            child: ElevatedButton(
              onPressed: () => context.pop(),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Oke'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menus = MainService.menus();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: widget.childAspectRatio,
      ),
      itemCount: menus.length,
      itemBuilder: (context, index) {
        final menu = menus[index];

        return _AnimatedMenuItem(
          controller: _controllers[index],
          iconPath: menu['iconPath'] as String,
          label: menu['label'] as String,
          iconSize: widget.iconSize,
          fontSize: widget.fontSize,
          onTap: () => _handleMenuTap(context, index),
        );
      },
    );
  }
}

/// Widget untuk setiap item menu dengan animasi terpisah
class _AnimatedMenuItem extends StatelessWidget {
  final AnimationController controller;
  final String iconPath;
  final String label;
  final double iconSize;
  final double fontSize;
  final VoidCallback onTap;

  const _AnimatedMenuItem({
    required this.controller,
    required this.iconPath,
    required this.label,
    required this.iconSize,
    required this.fontSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        // Use easeOutBack for scale but ensure opacity stays in 0-1 range
        final scale = Curves.easeOutBack.transform(controller.value);
        // Opacity uses easeOut (no overshoot)
        final opacity = Curves.easeOut.transform(controller.value);
        
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: child,
          ),
        );
      },
      child: _MenuCard(
        iconPath: iconPath,
        label: label,
        iconSize: iconSize,
        fontSize: fontSize,
        onTap: onTap,
      ),
    );
  }
}

/// Card menu individual dengan hover/tap effect
class _MenuCard extends StatefulWidget {
  final String iconPath;
  final String label;
  final double iconSize;
  final double fontSize;
  final VoidCallback onTap;

  const _MenuCard({
    required this.iconPath,
    required this.label,
    required this.iconSize,
    required this.fontSize,
    required this.onTap,
  });

  @override
  State<_MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<_MenuCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _pressController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressController.forward(),
      onTapUp: (_) => _pressController.reverse(),
      onTapCancel: () => _pressController.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                ClinicColor.primary.withValues(alpha: 0.15),
                ClinicColor.primary.withValues(alpha: 0.05),
              ],
            ),
            border: Border.all(
              color: ClinicColor.primary.withValues(alpha: 0.3),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ClinicColor.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    widget.iconPath,
                    fit: BoxFit.contain,
                    width: widget.iconSize,
                    height: widget.iconSize,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.menu_book_outlined,
                      size: widget.iconSize,
                      color: ClinicColor.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                flex: 2,
                child: Center(
                  child: Text(
                    widget.label,
                    style: ClinicTextStyle.h6Bold().copyWith(
                      fontSize: widget.fontSize,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
