import 'package:flutter/material.dart';
import 'package:flutter_clinic/presentation/misc/clinic_color.dart';
import 'package:flutter_clinic/presentation/misc/clinic_textstyle.dart';

import '../../../../domain/entities/patient.dart';
import '../../../../domain/entities/patient_reservation.dart';
import '../../../extension/datetime_formatter.dart';
import '../services/main_service.dart';

/// Widget yang menampilkan informasi klinik dalam bentuk grid yang responsif
/// Selalu menampilkan minimal 2 kolom untuk menghemat space
Widget clinicInformation({
  required List<Patient> patients,
  required List<PatientReservation> patientReservations,
}) =>
    LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // Grid strategy - selalu minimal 2 kolom:
        // - Mobile < 400: 2 columns (compact)
        // - Mobile 400-600: 2 columns  
        // - Tablet 600-900: 2-3 columns
        // - Desktop > 900: 4 columns
        final isCompact = width < 400;
        final isMobile = width < 600;
        final isTablet = width >= 600 && width < 900;

        int crossAxisCount;
        double childAspectRatio;
        double spacing;

        if (isCompact) {
          // Compact mobile: 2 columns, ratio lebih tinggi
          crossAxisCount = 2;
          childAspectRatio = 1.3; // Lebih square untuk 2 kolom
          spacing = 10;
        } else if (isMobile) {
          // Regular mobile: 2 columns
          crossAxisCount = 2;
          childAspectRatio = 1.5; // Lebih landscape
          spacing = 12;
        } else if (isTablet) {
          // Tablet: 3 columns
          crossAxisCount = 3;
          childAspectRatio = 1.6;
          spacing = 14;
        } else {
          // Desktop: 4 columns
          crossAxisCount = 4;
          childAspectRatio = 1.8;
          spacing = 16;
        }

        return _AnimatedInfoGrid(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          spacing: spacing,
          patients: patients,
          patientReservations: patientReservations,
          isCompact: isCompact,
        );
      },
    );

/// Grid informasi dengan animasi staggered yang dioptimalkan
class _AnimatedInfoGrid extends StatefulWidget {
  final int crossAxisCount;
  final double childAspectRatio;
  final double spacing;
  final List<Patient> patients;
  final List<PatientReservation> patientReservations;
  final bool isCompact;

  const _AnimatedInfoGrid({
    required this.crossAxisCount,
    required this.childAspectRatio,
    required this.spacing,
    required this.patients,
    required this.patientReservations,
    required this.isCompact,
  });

  @override
  State<_AnimatedInfoGrid> createState() => _AnimatedInfoGridState();
}

class _AnimatedInfoGridState extends State<_AnimatedInfoGrid>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    final dataCount = MainService.clinicInformationData().length;

    _controllers = List.generate(
      dataCount,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      ),
    );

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

  @override
  Widget build(BuildContext context) {
    final dataList = MainService.clinicInformationData();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: widget.spacing,
        mainAxisSpacing: widget.spacing,
        childAspectRatio: widget.childAspectRatio,
      ),
      itemCount: dataList.length,
      itemBuilder: (context, index) {
        final data = dataList[index];
        final String qty = switch (index) {
          0 => widget.patients.length.toString(),
          1 => widget.patientReservations
              .where((element) =>
                  (element.status == 'Menunggu' ||
                      element.status == 'Proses') &&
                  DateTimeFormatter.dMMMMyyy(element.scheduleTime) ==
                      DateTimeFormatter.dMMMMyyy(
                          DateTime.now().toString()))
              .length
              .toString(),
          _ => data['qty'] as String,
        };

        return _ClinicInfoCard(
          controller: _controllers[index],
          iconPath: data['iconPath'] as String,
          title: data['title'] as String,
          qty: qty,
          isCompact: widget.isCompact,
        );
      },
    );
  }
}

/// Card individual dengan desain modern - vertical layout untuk grid
class _ClinicInfoCard extends StatelessWidget {
  final AnimationController controller;
  final String iconPath;
  final String title;
  final String qty;
  final bool isCompact;

  const _ClinicInfoCard({
    required this.controller,
    required this.iconPath,
    required this.title,
    required this.qty,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final fadeValue = Curves.easeOut.transform(controller.value);
        final scaleValue = 0.9 + (0.1 * fadeValue);

        return Opacity(
          opacity: fadeValue.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scaleValue,
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              ClinicColor.primary.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: ClinicColor.primary.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
          ],
          border: Border.all(
            color: ClinicColor.primary.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header dengan icon - bagian atas card
              Container(
                padding: EdgeInsets.all(isCompact ? 10 : 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      ClinicColor.primary,
                      ClinicColor.primary.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isCompact ? 6 : 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Image.asset(
                        iconPath,
                        width: isCompact ? 20 : 24,
                        height: isCompact ? 20 : 24,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.medical_services_outlined,
                          color: ClinicColor.white,
                          size: isCompact ? 20 : 24,
                        ),
                      ),
                    ),
                    SizedBox(width: isCompact ? 6 : 8),
                    Expanded(
                      child: Text(
                        title,
                        style: ClinicTextStyle.h6Medium().copyWith(
                          color: ClinicColor.white,
                          fontSize: isCompact ? 10 : 12,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              // Content dengan qty - bagian bawah card
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(isCompact ? 10 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          qty,
                          style: ClinicTextStyle.h3Bold().copyWith(
                            fontSize: isCompact ? 24 : 28,
                            color: ClinicColor.primary,
                          ),
                        ),
                      ),
                    ],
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
