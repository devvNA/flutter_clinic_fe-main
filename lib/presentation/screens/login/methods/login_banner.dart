import 'package:flutter/material.dart';

import '../../../misc/clinic_color.dart';
import '../../../misc/clinic_textstyle.dart';
import '../../../misc/spacing.dart';

Widget loginBanner(BuildContext context, {bool isDesktop = true}) => isDesktop
    ? Flexible(
        flex: 1,
        fit: FlexFit.loose,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(color: ClinicColor.primary),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                verticalSpace(24),
                Image.asset(
                  'assets/images/img_clinic_logo_white.png',
                  width: 210,
                  fit: BoxFit.fitWidth,
                ),
                verticalSpace(24),
                Text(
                  'Embark on efficiency with a single click, discover the seamless world of clinic management!',
                  style: ClinicTextStyle.h3Medium().copyWith(
                    color: ClinicColor.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                Expanded(
                  flex: 12,
                  child: Image.asset(
                    'assets/images/img_doctor_bg.png',
                    width: MediaQuery.of(context).size.width / 2 - 150,
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ],
            ),
          ),
        ),
      )
    : Container(
        width: double.infinity,
        decoration: BoxDecoration(color: ClinicColor.primary),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/img_clinic_logo_white.png',
              width: 120,
              fit: BoxFit.fitWidth,
            ),
            verticalSpace(12),
            Text(
              'Embark on efficiency with a single click!',
              style: ClinicTextStyle.h5Medium().copyWith(
                color: ClinicColor.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
