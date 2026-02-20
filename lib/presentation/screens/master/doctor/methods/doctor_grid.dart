import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clinic/domain/entities/user.dart';
import 'package:flutter_clinic/presentation/misc/clinic_color.dart';
import 'package:flutter_clinic/presentation/misc/clinic_textstyle.dart';
import 'package:flutter_clinic/presentation/widgets/doctor_card_v2.dart';

import '../../../../blocs/master/doctor/get_doctors_bloc/get_doctors_bloc.dart';
import '../../../../extension/clinic_loading.dart';

/// Adaptive doctor grid without animations
/// Supports 1/2/3 columns based on screen width
class DoctorGrid extends StatelessWidget {
  final ScrollController scrollC;
  final User? user;
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;
  final String searchQuery;

  const DoctorGrid({
    super.key,
    required this.scrollC,
    required this.user,
    required this.refreshIndicatorKey,
    this.searchQuery = '',
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetDoctorsBloc, GetDoctorsState>(
      builder: (context, state) {
        return state.maybeWhen(
          orElse: () => _buildShimmerGrid(context),
          failed: (message) => _buildErrorState(context, message),
          success: (doctors, isNext) {
            if (doctors.isEmpty) {
              return _buildEmptyState(context);
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;

                // Responsive breakpoints
                final isCompact = width < 400;
                final isMobile = width < 600;
                final isTablet = width < 900;

                final crossAxisCount = isCompact || isMobile
                    ? 1
                    : isTablet
                        ? 2
                        : 3;

                final childAspectRatio = isCompact
                    ? 1.4
                    : isMobile
                        ? 1.5
                        : isTablet
                            ? 1.3
                            : 1.2;

                final spacing = isCompact ? 12.0 : 16.0;

                return RefreshIndicator(
                  key: refreshIndicatorKey,
                  backgroundColor: ClinicColor.white,
                  color: ClinicColor.primary,
                  strokeWidth: 3,
                  onRefresh: () async {
                    FocusScope.of(context).unfocus();
                    context
                        .read<GetDoctorsBloc>()
                        .add(const GetDoctorsEvent.getFirst(name: ''));
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollStartNotification) {
                        FocusScope.of(context).unfocus();
                      }
                      return false;
                    },
                    child: GridView.builder(
                      controller: scrollC,
                      padding: EdgeInsets.all(spacing),
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: childAspectRatio,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: doctors.length + (isNext ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < doctors.length) {
                          return DoctorCardV2(
                            doctor: doctors[index],
                            user: user,
                          );
                        } else {
                          // Loading indicator for pagination
                          return Center(
                            child: CircularProgressIndicator(
                              color: ClinicColor.primary,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildShimmerGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMobile = width < 600;
        final isTablet = width < 900;

        final crossAxisCount = isMobile
            ? 1
            : isTablet
                ? 2
                : 3;
        final childAspectRatio = isMobile ? 1.5 : 1.3;
        final spacing = 16.0;

        return GridView.builder(
          padding: EdgeInsets.all(spacing),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          itemCount: 6,
          itemBuilder: (context, index) => ClinicLoading.shimmerCard(context),
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: ClinicColor.danger.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Terjadi Kesalahan',
              style: ClinicTextStyle.h3SemiBold(),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: ClinicTextStyle.h5Regular().copyWith(
                color: ClinicColor.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context
                    .read<GetDoctorsBloc>()
                    .add(const GetDoctorsEvent.getFirst(name: ''));
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ClinicColor.primary,
                foregroundColor: ClinicColor.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isSearching = searchQuery.isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: isSearching
                    ? ClinicColor.warning.withValues(alpha: 0.1)
                    : ClinicColor.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSearching ? Icons.search_off_outlined : Icons.person_off_outlined,
                size: 56,
                color: isSearching
                    ? ClinicColor.warning.withValues(alpha: 0.7)
                    : ClinicColor.primary.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isSearching ? 'Dokter Tidak Ditemukan' : 'Tidak Ada Data Dokter',
              style: ClinicTextStyle.h3SemiBold(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isSearching
                  ? 'Tidak ada dokter dengan nama "$searchQuery"'
                  : 'Belum ada dokter yang terdaftar dalam sistem',
              style: ClinicTextStyle.h5Regular().copyWith(
                color: ClinicColor.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context
                    .read<GetDoctorsBloc>()
                    .add(const GetDoctorsEvent.getFirst(name: ''));
              },
              icon: Icon(isSearching ? Icons.arrow_back : Icons.refresh),
              label: Text(isSearching ? 'Kembali' : 'Muat Ulang'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ClinicColor.primary,
                foregroundColor: ClinicColor.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
