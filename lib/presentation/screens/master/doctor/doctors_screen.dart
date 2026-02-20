import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clinic/presentation/blocs/master/doctor/get_doctors_bloc/get_doctors_bloc.dart';
import 'package:flutter_clinic/presentation/screens/master/doctor/add_doctor_screen.dart';
import 'package:flutter_clinic/presentation/screens/master/doctor/methods/doctor_grid.dart';
import 'package:flutter_clinic/presentation/screens/master/doctor/methods/doctors_appbar.dart';
import 'package:go_router/go_router.dart';

import '../../../blocs/auth/get_user/get_user_bloc.dart';
import '../../../misc/clinic_color.dart';
import '../../../misc/clinic_textstyle.dart';

class DoctorsScreen extends StatefulWidget {
  static const routerName = 'doctors';
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final GlobalKey<RefreshIndicatorState> refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _isNext = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadDoctors();

    _scrollController.addListener(() {
      if (_scrollController.position.maxScrollExtent ==
          _scrollController.offset) {
        _isNext = context.read<GetDoctorsBloc>().isNext;
        if (_isNext) {
          context.read<GetDoctorsBloc>().add(
                GetDoctorsEvent.getNext(name: _searchController.text),
              );
        }
      }
    });
  }

  void _loadDoctors() {
    context.read<GetDoctorsBloc>().add(
          const GetDoctorsEvent.getFirst(name: ''),
        );
  }

  void _onSearchChanged(String value) {
    setState(() => _isSearching = value.isNotEmpty);
    // Debounce search
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted && _searchController.text == value) {
        context.read<GetDoctorsBloc>().add(
              GetDoctorsEvent.getFirst(name: value),
            );
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() => _isSearching = false);
    _loadDoctors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<GetUserBloc>().state.whenOrNull(
          success: (user) => user,
        );

    final isAdmin = user != null && user.role == 'admin';

    return Scaffold(
      backgroundColor: ClinicColor.lightBg,
      resizeToAvoidBottomInset: true,
      appBar: doctorsAppbar(context: context, user: user),
      body: SafeArea(
        child: Column(
          children: [
            // Modern Search Header
            _buildSearchHeader(),
            // Doctor Grid
            Expanded(
              child: DoctorGrid(
                scrollC: _scrollController,
                user: user,
                refreshIndicatorKey: refreshIndicatorKey,
                searchQuery: _searchController.text,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.mediumImpact();
                context.goNamed(AddDoctorScreen.routerName);
              },
              backgroundColor: ClinicColor.primary,
              foregroundColor: ClinicColor.white,
              icon: const Icon(Icons.add),
              label: Text(
                'Tambah Dokter',
                style: ClinicTextStyle.h5SemiBold(),
              ),
              elevation: 4,
              highlightElevation: 8,
            )
          : null,
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: ClinicColor.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ClinicColor.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: ClinicColor.lightBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _searchFocusNode.hasFocus
                      ? ClinicColor.primary
                      : ClinicColor.border,
                  width: 1.5,
                ),
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Cari dokter berdasarkan nama...',
                  hintStyle: ClinicTextStyle.h5Regular().copyWith(
                    color: ClinicColor.grey,
                  ),
                  prefixIcon: Icon(
                    CupertinoIcons.search,
                    color: _searchFocusNode.hasFocus
                        ? ClinicColor.primary
                        : ClinicColor.grey,
                  ),
                  suffixIcon: _isSearching
                      ? IconButton(
                          icon: Icon(
                            Icons.close,
                            color: ClinicColor.grey,
                          ),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                style: ClinicTextStyle.h5Regular(),
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  context.read<GetDoctorsBloc>().add(
                        GetDoctorsEvent.getFirst(name: value),
                      );
                },
              ),
            ),
          ),
          // Stats & Info
          BlocBuilder<GetDoctorsBloc, GetDoctorsState>(
            builder: (context, state) {
              return state.maybeWhen(
                success: (doctors, isNext) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: ClinicColor.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 14,
                                color: ClinicColor.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${doctors.length} Dokter',
                                style: ClinicTextStyle.h6Medium().copyWith(
                                  color: ClinicColor.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (_isSearching)
                          Flexible(
                            child: Text(
                              'Hasil: "${_searchController.text}"',
                              style: ClinicTextStyle.h6Regular().copyWith(
                                color: ClinicColor.grey,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                      ],
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              );
            },
          ),
        ],
      ),
    );
  }
}
