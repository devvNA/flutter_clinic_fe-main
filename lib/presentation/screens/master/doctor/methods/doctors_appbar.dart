import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_clinic/domain/entities/user.dart';

import '../../../../misc/clinic_color.dart';
import '../../../../misc/clinic_textstyle.dart';

PreferredSizeWidget doctorsAppbar({
  required BuildContext context,
  required User? user,
}) =>
    AppBar(
      backgroundColor: ClinicColor.primary,
      foregroundColor: ClinicColor.white,
      elevation: 0,
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.person_2_fill,
            size: 22,
            color: ClinicColor.white.withValues(alpha: 0.9),
          ),
          const SizedBox(width: 10),
          Text(
            'Data Dokter',
            style: ClinicTextStyle.h3SemiBold().copyWith(
              color: ClinicColor.white,
            ),
          ),
        ],
      ),
      actions: const [
        // Tombol add dipindahkan ke FAB
        SizedBox(width: 48),
      ],
    );
