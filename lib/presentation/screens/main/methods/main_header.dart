import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clinic/data/datasources/auth/auth_external_datasource.dart';
import 'package:flutter_clinic/presentation/blocs/theme/toggle_theme_bloc/toggle_theme_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../data/datasources/auth/auth_local_datasource.dart';
import '../../../blocs/auth/logout/logout_bloc.dart';
import '../../../extension/clinic_alert.dart';
import '../../../extension/datetime_formatter.dart';
import '../../../misc/clinic_color.dart';
import '../../../misc/clinic_textstyle.dart';
import '../../../misc/spacing.dart';
import '../../splash/splash_screen.dart';

/// Header utama dengan animasi fade-in dan layout responsif
List<Widget> mainHeader({
  required BuildContext context,
  required bool isDark,
  required Function(bool value) onChanged,
}) =>
    [
      _AnimatedHeader(
        isDark: isDark,
        onChanged: onChanged,
      ),
      verticalSpace(12),
      const _AnimatedDivider(),
      verticalSpace(12),
    ];

/// Header dengan animasi fade-in dan slide-up
class _AnimatedHeader extends StatefulWidget {
  final bool isDark;
  final Function(bool value) onChanged;

  const _AnimatedHeader({
    required this.isDark,
    required this.onChanged,
  });

  @override
  State<_AnimatedHeader> createState() => _AnimatedHeaderState();
}

class _AnimatedHeaderState extends State<_AnimatedHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _controller.forward();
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isCompact = width < 360;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo dan tanggal section
              Flexible(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo dengan animasi fade-in
                    Hero(
                      tag: 'clinic-logo',
                      child: Material(
                        color: Colors.transparent,
                        child: FadeInImage(
                          placeholder: const AssetImage(
                              'assets/images/img_placeholder.png'),
                          image: AssetImage(widget.isDark
                              ? 'assets/images/img_clinic_logo_white.png'
                              : 'assets/images/img_clinic_logo.png'),
                          width: isCompact ? 100 : 120,
                          fit: BoxFit.contain,
                          fadeInDuration: const Duration(milliseconds: 300),
                          fadeOutDuration: const Duration(milliseconds: 300),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Tanggal dengan format lengkap
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ClinicColor.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        DateTimeFormatter.fullDatetimeNow(),
                        style: ClinicTextStyle.h6SemiBold().copyWith(
                          color: ClinicColor.primary,
                          fontSize: isCompact ? 11 : 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              // Actions section (theme toggle & logout)
              Flexible(
                flex: 2,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Theme toggle dengan tooltip
                    _ThemeToggle(
                      isDark: widget.isDark,
                      onChanged: widget.onChanged,
                    ),
                    // Logout button dengan tooltip
                    _LogoutButton(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Theme toggle button dengan animasi
class _ThemeToggle extends StatefulWidget {
  final bool isDark;
  final Function(bool value) onChanged;

  const _ThemeToggle({
    required this.isDark,
    required this.onChanged,
  });

  @override
  State<_ThemeToggle> createState() => _ThemeToggleState();
}

class _ThemeToggleState extends State<_ThemeToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    if (widget.isDark) {
      _rotationController.value = 0.5;
    }
  }

  @override
  void didUpdateWidget(covariant _ThemeToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDark != oldWidget.isDark) {
      if (widget.isDark) {
        _rotationController.forward();
      } else {
        _rotationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.isDark ? 'Mode Gelap Aktif' : 'Mode Terang Aktif',
      child: BlocBuilder<ToggleThemeBloc, ToggleThemeState>(
        builder: (context, state) {
          return Switch.adaptive(
            value: widget.isDark,
            // ignore: deprecated_member_use
            activeColor: ClinicColor.primary,
            thumbIcon: WidgetStateProperty.resolveWith(
              (states) => Icon(
                widget.isDark
                    ? CupertinoIcons.moon_stars_fill
                    : CupertinoIcons.sun_max_fill,
                color: widget.isDark ? ClinicColor.white : ClinicColor.orange,
                size: 18,
              ),
            ),
            onChanged: (value) => widget.onChanged(value),
          );
        },
      ),
    );
  }
}

/// Logout button dengan animasi press effect
class _LogoutButton extends StatefulWidget {
  @override
  State<_LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<_LogoutButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Keluar',
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) => _pressController.reverse(),
        onTapCancel: () => _pressController.reverse(),
        onTap: () => _confirmLogoutDialog(context),
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ClinicColor.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.logout_rounded,
              size: 24,
              color: ClinicColor.danger,
            ),
          ),
        ),
      ),
    );
  }

  Future<dynamic> _confirmLogoutDialog(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => BlocProvider(
        create: (context) => LogoutBloc(AuthExternalDatasource()),
        child: BlocListener<LogoutBloc, LogoutState>(
          listener: (context, state) {
            state.maybeWhen(
              orElse: () {},
              success: (message) {
                ClinicAlert.successful(context: context, content: message);
                context.goNamed(SplashScreen.routerName);
              },
              failed: (message) async {
                ClinicAlert.error(context: context, content: message);
                context.goNamed(SplashScreen.routerName);
                await AuthLocalDatasource().removeAuthData();
                await AuthLocalDatasource().removeToken();
              },
            );
          },
          child: AlertDialog.adaptive(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.logout_rounded,
                  color: ClinicColor.danger,
                ),
                const SizedBox(width: 8),
                Text(
                  'Konfirmasi',
                  style: ClinicTextStyle.h3SemiBold(),
                ),
              ],
            ),
            content: Text(
              'Apakah anda yakin ingin logout?',
              style: ClinicTextStyle.h4Regular(),
            ),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                style: TextButton.styleFrom(
                  foregroundColor: ClinicColor.grey,
                ),
                child: Text(
                  'Batal',
                  style: ClinicTextStyle.h4Medium(),
                ),
              ),
              BlocBuilder<LogoutBloc, LogoutState>(
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () => ElevatedButton(
                      onPressed: () => context
                          .read<LogoutBloc>()
                          .add(const LogoutEvent.doLogout()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ClinicColor.danger,
                        foregroundColor: ClinicColor.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Ya, Keluar',
                        style: ClinicTextStyle.h4Medium(),
                      ),
                    ),
                    loading: () => ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ClinicColor.danger,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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

/// Divider dengan animasi fade-in
class _AnimatedDivider extends StatefulWidget {
  const _AnimatedDivider();

  @override
  State<_AnimatedDivider> createState() => _AnimatedDividerState();
}

class _AnimatedDividerState extends State<_AnimatedDivider>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _widthAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _widthAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _widthAnimation,
      builder: (context, child) {
        return FractionallySizedBox(
          widthFactor: _widthAnimation.value,
          child: child,
        );
      },
      child: Divider(
        color: ClinicColor.border,
        thickness: 1,
      ),
    );
  }
}
