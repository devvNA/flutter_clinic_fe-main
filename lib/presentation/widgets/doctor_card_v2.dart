// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clinic/data/datasources/master/doctor/doctor_external_datasource.dart';
import 'package:flutter_clinic/domain/entities/doctor.dart';
import 'package:flutter_clinic/domain/entities/user.dart';
import 'package:flutter_clinic/presentation/screens/master/doctor/edit_doctor_screen.dart';
import 'package:go_router/go_router.dart';

import '../blocs/master/doctor/delete_doctor_bloc/delete_doctor_bloc.dart';
import '../blocs/master/doctor/get_doctors_bloc/get_doctors_bloc.dart';
import '../extension/clinic_alert.dart';
import '../misc/clinic_color.dart';
import '../misc/clinic_textstyle.dart';
import '../misc/spacing.dart';

/// Modern vertical doctor card with gradient header
class DoctorCardV2 extends StatefulWidget {
  final Doctor doctor;
  final User? user;

  const DoctorCardV2({
    super.key,
    required this.doctor,
    this.user,
  });

  @override
  State<DoctorCardV2> createState() => _DoctorCardV2State();
}

class _DoctorCardV2State extends State<DoctorCardV2> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () => _showDetailDialog(context),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: ClinicColor.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ClinicColor.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gradient Header with Photo
              _buildHeader(),
              // Content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & Specialization
                    Text(
                      widget.doctor.name,
                      style: ClinicTextStyle.h4SemiBold(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    verticalSpace(4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: ClinicColor.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.doctor.specialization,
                        style: ClinicTextStyle.h6Medium().copyWith(
                          color: ClinicColor.primary,
                        ),
                      ),
                    ),
                    verticalSpace(10),
                    // Contact Info
                    _buildInfoRow(
                      icon: Icons.phone_outlined,
                      text: widget.doctor.phone,
                    ),
                    verticalSpace(6),
                    _buildInfoRow(
                      icon: Icons.email_outlined,
                      text: widget.doctor.email,
                      isEmail: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ClinicColor.primary,
            ClinicColor.primary.withValues(alpha: 0.8),
            const Color(0xFF0055bb),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ClinicColor.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -10,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ClinicColor.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          // Photo
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ClinicColor.white,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: ClinicColor.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: FadeInImage(
                    placeholder:
                        const AssetImage('assets/images/img_placeholder.png'),
                    image: widget.doctor.photo != null &&
                            widget.doctor.photo!.contains('https')
                        ? NetworkImage(widget.doctor.photo!)
                        : NetworkImage(
                            'http://www.laravel-clinic-be.test/storage/doctors/${widget.doctor.photo}'),
                    imageErrorBuilder: (context, error, stackTrace) =>
                        Image.asset('assets/images/img_placeholder.png'),
                    fit: BoxFit.cover,
                    fadeInDuration: const Duration(milliseconds: 250),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    bool isEmail = false,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: ClinicColor.grey,
        ),
        horizontalSpaces(6),
        Expanded(
          child: Text(
            text,
            style: ClinicTextStyle.h6Regular().copyWith(
              color: ClinicColor.grey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showDetailDialog(BuildContext context) {
    HapticFeedback.lightImpact();
    detailDoctorDialogV2(
      context: context,
      doctor: widget.doctor,
      user: widget.user,
      onTapDelete: () {
        context.pop();
        confirmDeleteDialog(context);
      },
      onTapEdit: () {
        context.pop();
        context.goNamed(EditDoctorScreen.routerName, extra: widget.doctor);
      },
    );
  }

  Future<dynamic> confirmDeleteDialog(BuildContext context) {
    return showAdaptiveDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => BlocProvider(
        create: (context) => DeleteDoctorBloc(DoctorExternalDatasource()),
        child: BlocListener<DeleteDoctorBloc, DeleteDoctorState>(
          listener: (context, state) {
            state.maybeWhen(
              orElse: () {},
              success: (message) {
                ClinicAlert.successful(context: context, content: message);
                context
                    .read<GetDoctorsBloc>()
                    .add(const GetDoctorsEvent.getFirst(name: ''));
                context.pop();
              },
              failed: (message) {
                ClinicAlert.error(context: context, content: message);
              },
            );
          },
          child: AlertDialog.adaptive(
            title: Text(
              'Konfirmasi Hapus',
              style: ClinicTextStyle.h3SemiBold(),
            ),
            content: Text(
              'Apakah Anda yakin ingin menghapus dr. ${widget.doctor.name}?',
              style: ClinicTextStyle.h4Regular(),
            ),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  'Batal',
                  style: ClinicTextStyle.h5Medium()
                      .copyWith(color: ClinicColor.grey),
                ),
              ),
              BlocBuilder<DeleteDoctorBloc, DeleteDoctorState>(
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () => ElevatedButton(
                      onPressed: () => context.read<DeleteDoctorBloc>().add(
                            DeleteDoctorEvent.doDelete(id: widget.doctor.id),
                          ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ClinicColor.danger,
                        foregroundColor: ClinicColor.white,
                      ),
                      child: Text(
                        'Hapus',
                        style: ClinicTextStyle.h5SemiBold(),
                      ),
                    ),
                    loading: () => ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ClinicColor.danger,
                      ),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: ClinicColor.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Enhanced detail dialog with modern card-style layout
Future<dynamic> detailDoctorDialogV2({
  required BuildContext context,
  required Doctor doctor,
  required User? user,
  required VoidCallback onTapDelete,
  required VoidCallback onTapEdit,
}) {
  return showAdaptiveDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      elevation: 8,
      shadowColor: ClinicColor.black.withValues(alpha: 0.2),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 650),
        padding: const EdgeInsets.all(0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with gradient and photo
            _buildDialogHeader(doctor),
            // Content - Grouped Information
            Flexible(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Group: Identitas Profesional
                    _buildInfoGroup(
                      title: 'Identitas Profesional',
                      children: [
                        _buildCompactDetailItem(
                          icon: Icons.badge_outlined,
                          label: 'SIP',
                          value: doctor.sip,
                        ),
                        _buildCompactDetailItem(
                          icon: Icons.health_and_safety_outlined,
                          label: 'ID IHS',
                          value: doctor.idIhs ?? '-',
                        ),
                      ],
                    ),
                    verticalSpace(16),
                    // Group: Identitas Pribadi
                    _buildInfoGroup(
                      title: 'Identitas Pribadi',
                      children: [
                        _buildCompactDetailItem(
                          icon: Icons.credit_card_outlined,
                          label: 'NIK',
                          value: doctor.nik ?? '-',
                        ),
                      ],
                    ),
                    verticalSpace(16),
                    // Group: Kontak
                    _buildInfoGroup(
                      title: 'Informasi Kontak',
                      children: [
                        _buildCompactDetailItem(
                          icon: Icons.phone_outlined,
                          label: 'Telepon',
                          value: doctor.phone,
                          valueColor: ClinicColor.primary,
                        ),
                        _buildCompactDetailItem(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: doctor.email,
                          valueColor: ClinicColor.primary,
                        ),
                        _buildCompactDetailItem(
                          icon: Icons.location_on_outlined,
                          label: 'Alamat',
                          value: doctor.address ?? '-',
                          isLast: true,
                        ),
                      ],
                    ),
                    // Bottom spacing
                    verticalSpace(8),
                  ],
                ),
              ),
            ),
            // Actions
            if (user != null && user.role == 'admin')
              _buildActionButtons(onTapDelete, onTapEdit),
          ],
        ),
      ),
    ),
  );
}

/// Build dialog header with gradient background
Widget _buildDialogHeader(Doctor doctor) {
  return Container(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          ClinicColor.primary,
          const Color(0xFF0055bb),
          ClinicColor.primary.withValues(alpha: 0.9),
        ],
      ),
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(24),
      ),
    ),
    child: Column(
      children: [
        // Photo with shadow and ring
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: ClinicColor.white,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: ClinicColor.black.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipOval(
            child: SizedBox(
              width: 100,
              height: 100,
              child: FadeInImage(
                placeholder:
                    const AssetImage('assets/images/img_placeholder.png'),
                image: doctor.photo != null && doctor.photo!.contains('https')
                    ? NetworkImage(doctor.photo!)
                    : NetworkImage(
                        'http://www.laravel-clinic-be.test/storage/doctors/${doctor.photo}'),
                imageErrorBuilder: (context, error, stackTrace) =>
                    Image.asset('assets/images/img_placeholder.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        verticalSpace(16),
        // Name
        Text(
          doctor.name,
          style: ClinicTextStyle.h3SemiBold().copyWith(
            color: ClinicColor.white,
            shadows: [
              Shadow(
                color: ClinicColor.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        verticalSpace(8),
        // Specialization badge
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: ClinicColor.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: ClinicColor.white.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Text(
            doctor.specialization,
            style: ClinicTextStyle.h5SemiBold().copyWith(
              color: ClinicColor.white,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Build info group with title
Widget _buildInfoGroup({
  required String title,
  required List<Widget> children,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ClinicColor.lightBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: ClinicColor.border.withValues(alpha: 0.5),
        width: 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Group title
        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: ClinicColor.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            horizontalSpaces(8),
            Text(
              title,
              style: ClinicTextStyle.h6SemiBold().copyWith(
                color: ClinicColor.grey,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Column(
            children: [
              verticalSpace(12),
              ...children,
            ],
          ),
        ),
      ],
    ),
  );
}

/// Build compact detail item
Widget _buildCompactDetailItem({
  required IconData icon,
  required String label,
  required String value,
  Color? valueColor,
  bool isLast = false,
}) {
  return Padding(
    padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Icon
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: ClinicColor.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: ClinicColor.primary,
          ),
        ),
        horizontalSpaces(12),
        // Label and Value
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$label: ',
                style: ClinicTextStyle.h6Regular().copyWith(
                  color: ClinicColor.grey,
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: ClinicTextStyle.h5Medium().copyWith(
                    color: valueColor ?? ClinicColor.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Build action buttons
Widget _buildActionButtons(VoidCallback onDelete, VoidCallback onEdit) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ClinicColor.white,
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(24),
      ),
      boxShadow: [
        BoxShadow(
          color: ClinicColor.black.withValues(alpha: 0.05),
          blurRadius: 8,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: Row(
      children: [
        // Delete button
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline,
              color: ClinicColor.danger,
              size: 20,
            ),
            label: Text(
              'Hapus',
              style: ClinicTextStyle.h5SemiBold()
                  .copyWith(color: ClinicColor.danger),
            ),
            style: OutlinedButton.styleFrom(
              side:
                  BorderSide(color: ClinicColor.danger.withValues(alpha: 0.5)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        horizontalSpaces(12),
        // Edit button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              size: 20,
            ),
            label: Text(
              'Edit',
              style: ClinicTextStyle.h5SemiBold(),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: ClinicColor.primary,
              foregroundColor: ClinicColor.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
