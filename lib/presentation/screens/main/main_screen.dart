// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clinic/data/datasources/satu_sehat/satu_sehat_local_datasource.dart';
import 'package:flutter_clinic/data/datasources/theme/theme_local_datasource.dart';
import 'package:flutter_clinic/domain/entities/patient.dart';
import 'package:flutter_clinic/domain/entities/patient_reservation.dart';
import 'package:flutter_clinic/domain/entities/user.dart';
import 'package:flutter_clinic/presentation/blocs/auth/get_user/get_user_bloc.dart';
import 'package:flutter_clinic/presentation/blocs/master/patient/get_patients_bloc/get_patients_bloc.dart';
import 'package:flutter_clinic/presentation/blocs/patient_reservation/get_patient_reservations_bloc/get_patient_reservations_bloc.dart';
import 'package:flutter_clinic/presentation/blocs/satu_sehat/ss_get_token_bloc/ss_get_token_bloc.dart';
import 'package:flutter_clinic/presentation/blocs/theme/toggle_theme_bloc/toggle_theme_bloc.dart';
import 'package:flutter_clinic/presentation/extension/clinic_loading.dart';
import 'package:flutter_clinic/presentation/extension/datetime_formatter.dart';
import 'package:flutter_clinic/presentation/misc/clinic_color.dart';
import 'package:flutter_clinic/presentation/misc/clinic_textstyle.dart';
import 'package:flutter_clinic/presentation/misc/clinic_theme.dart';
import 'package:flutter_clinic/presentation/misc/spacing.dart';
import 'package:flutter_clinic/presentation/screens/login/login_screen.dart';
import 'package:flutter_clinic/presentation/screens/main/methods/clinic_information.dart';
import 'package:flutter_clinic/presentation/screens/main/methods/main_header.dart';
import 'package:flutter_clinic/presentation/screens/main/methods/menu.dart';
import 'package:flutter_clinic/presentation/screens/patient_reservation/patient_reservation_service.dart';
import 'package:flutter_clinic/presentation/widgets/patient_reservation_card.dart';
import 'package:go_router/go_router.dart';

import '../../extension/clinic_alert.dart';

class MainScreen extends StatefulWidget {
  static const routerName = '/main';
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  bool isDark = false;
  late AnimationController _welcomeAnimationController;

  @override
  void initState() {
    super.initState();
    _welcomeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    setState(() {
      Future.delayed(const Duration(seconds: 0), () async {
        isDark = await ThemeLocalDatasource().getToggle();
        context.read<ToggleThemeBloc>().add(ToggleThemeEvent.toggle(
            themeRequest:
                isDark ? ClinicTheme.darkTheme() : ClinicTheme.lightTheme()));

        context
            .read<GetPatientReservationsBloc>()
            .add(const GetPatientReservationsEvent.doGet(patient: ''));
        context
            .read<GetPatientsBloc>()
            .add(const GetPatientsEvent.getFirst(patient: ''));

        // Get Satu Sehat Token
        String? satuSehatToken = await SatuSehatLocalDatasource().getToken();

        if (satuSehatToken == null) {
          context.read<SsGetTokenBloc>().add(const SsGetTokenEvent.doGet());
        } else {
          await SatuSehatLocalDatasource().removeToken().then((value) {
            context.read<SsGetTokenBloc>().add(const SsGetTokenEvent.doGet());
          });
        }
      });
    });
    context.read<GetUserBloc>().add(const GetUserEvent.doGet());

    // Delay welcome animation
    Future.delayed(const Duration(milliseconds: 400), () {
      _welcomeAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _welcomeAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Theme.of(context).colorScheme.surface,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
    );

    final GlobalKey<RefreshIndicatorState> refreshIndicatorKey =
        GlobalKey<RefreshIndicatorState>();

    User? user =
        context.watch<GetUserBloc>().state.whenOrNull(success: (user) => user);
    List<Patient> patients = context
            .watch<GetPatientsBloc>()
            .state
            .whenOrNull(success: (patients, isNext) => patients) ??
        [];
    List<PatientReservation> patientReservations = context
            .watch<GetPatientReservationsBloc>()
            .state
            .whenOrNull(
                success: (patientReservations) => patientReservations) ??
        [];

    return BlocListener<GetUserBloc, GetUserState>(
      listener: (context, state) {
        state.maybeWhen(
          orElse: () {},
          failed: (message) {
            ClinicAlert.error(context: context, content: message);
            context.goNamed(LoginScreen.routerName);
          },
        );
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: RefreshIndicator(
              key: refreshIndicatorKey,
              backgroundColor: ClinicColor.white,
              color: ClinicColor.primary,
              strokeWidth: 3,
              onRefresh: () async {
                await Future.delayed(
                  const Duration(seconds: 0),
                  () {
                    context.read<GetPatientReservationsBloc>().add(
                        const GetPatientReservationsEvent.doGet(patient: ''));
                    context
                        .read<GetPatientsBloc>()
                        .add(const GetPatientsEvent.getFirst(patient: ''));
                  },
                );
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 360;

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      ...mainHeader(
                        context: context,
                        isDark: isDark,
                        onChanged: (value) {
                          setState(() {
                            isDark = value;
                            Future.delayed(
                              const Duration(seconds: 0),
                              () async {
                                await ThemeLocalDatasource().saveToggle(isDark);
                              },
                            );
                            context.read<ToggleThemeBloc>().add(
                                ToggleThemeEvent.toggle(
                                    themeRequest: isDark
                                        ? ClinicTheme.darkTheme()
                                        : ClinicTheme.lightTheme()));
                          });
                        },
                      ),
                      // Welcome section dengan animasi
                      _WelcomeSection(
                        user: user,
                        animationController: _welcomeAnimationController,
                        isCompact: isCompact,
                      ),
                      verticalSpace(isCompact ? 12 : 16),
                      // Clinic information cards
                      clinicInformation(
                        patients: patients,
                        patientReservations: patientReservations,
                      ),
                      // Menu grid
                      ...menu(
                        context: context,
                        user: user,
                      ),
                      // Today's patients section
                      _TodaysPatientsHeader(
                        reservationsCount: patientReservations
                            .where((element) =>
                                DateTimeFormatter.dMMMMyyy(
                                    element.scheduleTime) ==
                                DateTimeFormatter.dMMMMyyy(
                                    DateTime.now().toString()))
                            .length,
                      ),
                      verticalSpace(14),
                      // Patient reservations list
                      _PatientReservationsList(
                        refreshIndicatorKey: refreshIndicatorKey,
                      ),
                      verticalSpace(20),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Welcome section dengan animasi fade-in dan layout responsif
class _WelcomeSection extends StatelessWidget {
  final User? user;
  final AnimationController animationController;
  final bool isCompact;

  const _WelcomeSection({
    required this.user,
    required this.animationController,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final role = user != null && user!.role.isNotEmpty
        ? user!.role
            .substring(1)
            .replaceRange(0, 0, user!.role[0].toUpperCase())
        : "-";

    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: animationController,
              curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
            ),
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animationController,
                curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
              ),
            ),
            child: child,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(isCompact ? 14 : 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ClinicColor.primary.withValues(alpha: 0.15),
              ClinicColor.primary.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ClinicColor.primary.withValues(alpha: 0.2),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isNarrow = width < 400;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome text dengan icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ClinicColor.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.waving_hand_rounded,
                        color: ClinicColor.primary,
                        size: isCompact ? 20 : 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang,',
                            style: ClinicTextStyle.h6Regular().copyWith(
                              color: ClinicColor.grey,
                              fontSize: isCompact ? 12 : 14,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.name ?? "User",
                            style: ClinicTextStyle.h4SemiBold().copyWith(
                              fontSize: isCompact ? 16 : 18,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isNarrow)
                  const SizedBox(height: 10)
                else
                  const SizedBox(height: 8),
                // Role badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: ClinicColor.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_outline,
                        color: ClinicColor.white,
                        size: isCompact ? 14 : 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Login sebagai: $role',
                        style: ClinicTextStyle.h6Medium().copyWith(
                          color: ClinicColor.white,
                          fontSize: isCompact ? 11 : 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Header untuk section pasien hari ini
class _TodaysPatientsHeader extends StatefulWidget {
  final int reservationsCount;

  const _TodaysPatientsHeader({required this.reservationsCount});

  @override
  State<_TodaysPatientsHeader> createState() => _TodaysPatientsHeaderState();
}

class _TodaysPatientsHeaderState extends State<_TodaysPatientsHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FadeTransition(
          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOut),
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-0.2, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: _controller, curve: Curves.easeOut),
            ),
            child: child,
          ),
        );
      },
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: ClinicColor.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.people_outline,
              color: ClinicColor.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pasien Hari Ini',
              style: ClinicTextStyle.h4SemiBold().copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          // Badge dengan jumlah pasien
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: widget.reservationsCount > 0
                  ? ClinicColor.success.withValues(alpha: 0.15)
                  : ClinicColor.grey.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${widget.reservationsCount} pasien',
              style: ClinicTextStyle.h6SemiBold().copyWith(
                color: widget.reservationsCount > 0
                    ? ClinicColor.success
                    : ClinicColor.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// List pasien hari ini dengan animasi staggered
class _PatientReservationsList extends StatelessWidget {
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey;

  const _PatientReservationsList({required this.refreshIndicatorKey});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetPatientReservationsBloc, GetPatientReservationsState>(
      builder: (context, state) {
        return state.maybeWhen(
          orElse: () => ClinicLoading.shimmer(context),
          failed: (message) => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ClinicColor.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: ClinicColor.danger,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: ClinicTextStyle.h4Regular()
                        .copyWith(color: ClinicColor.danger),
                  ),
                ),
              ],
            ),
          ),
          success: (patientReservations) {
            List<PatientReservation> reservations = patientReservations
                .where((element) =>
                    DateTimeFormatter.dMMMMyyy(element.scheduleTime) ==
                    DateTimeFormatter.dMMMMyyy(DateTime.now().toString()))
                .toList();

            if (reservations.isEmpty) {
              return _EmptyState();
            }

            return Column(
              children: reservations.asMap().entries.map((entry) {
                final index = entry.key;
                final reservation = entry.value;

                return _AnimatedReservationCard(
                  reservation: reservation,
                  index: index,
                );
              }).toList(),
            );
          },
        );
      },
    );
  }
}

/// Empty state saat tidak ada pasien
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: ClinicColor.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ClinicColor.border,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 48,
            color: ClinicColor.grey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada pasien hari ini',
            style: ClinicTextStyle.h4Regular().copyWith(
              color: ClinicColor.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Pasien yang melakukan reservasi akan muncul di sini',
            style: ClinicTextStyle.h6Regular().copyWith(
              color: ClinicColor.grey.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Card pasien dengan animasi staggered
class _AnimatedReservationCard extends StatefulWidget {
  final PatientReservation reservation;
  final int index;

  const _AnimatedReservationCard({
    required this.reservation,
    required this.index,
  });

  @override
  State<_AnimatedReservationCard> createState() =>
      _AnimatedReservationCardState();
}

class _AnimatedReservationCardState extends State<_AnimatedReservationCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    final delay = widget.index * 0.1;

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(
          delay,
          (delay + 0.5).clamp(0.0, 1.0),
          curve: Curves.easeOut,
        ),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(
          delay,
          (delay + 0.5).clamp(0.0, 1.0),
          curve: Curves.easeOut,
        ),
      ),
    );

    Future.delayed(Duration(milliseconds: 1000 + (widget.index * 100)), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: PatientReservationCard(
          patientReservation: widget.reservation,
          statusColor: PatientReservationService.statusColor(
            widget.reservation.status,
          ),
        ),
      ),
    );
  }
}
