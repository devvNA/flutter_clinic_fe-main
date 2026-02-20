import 'package:flutter/material.dart';
import 'package:flutter_clinic/presentation/misc/clinic_color.dart';
import 'package:flutter_clinic/presentation/misc/clinic_textstyle.dart';
import 'package:shimmer/shimmer.dart';

import '../misc/spacing.dart';

class ClinicLoading {
  static buttonCircular() => ElevatedButton(
        onPressed: () {},
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: ClinicColor.white,
          ),
        ),
      );

  static dropdown(BuildContext context) => Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.onBackground,
            ),
          ),
          horizontalSpaces(14),
          Text(
            'Loading..',
            style: ClinicTextStyle.h4Regular(),
          )
        ],
      );

  static textButtonCircular() => TextButton(
        onPressed: () {},
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            color: ClinicColor.danger,
            strokeWidth: 2,
          ),
        ),
      );

  static shimmer(BuildContext context) => ListView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: 4,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            minVerticalPadding: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            splashColor: ClinicColor.primary.withValues(alpha: 0.2),
            horizontalTitleGap: 7,
            titleAlignment: ListTileTitleAlignment.center,
            leading: SizedBox(
              width: 20,
              height: 20,
              child: Shimmer.fromColors(
                baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: ClinicColor.grey,
                    borderRadius: BorderRadius.circular(36),
                  ),
                ),
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                  highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2,
                    height: 18,
                    decoration: BoxDecoration(
                      color: ClinicColor.grey,
                      borderRadius: BorderRadius.circular(36),
                    ),
                  ),
                ),
                verticalSpace(4),
                Shimmer.fromColors(
                  baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                  highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2,
                    height: 18,
                    decoration: BoxDecoration(
                      color: ClinicColor.grey,
                      borderRadius: BorderRadius.circular(36),
                    ),
                  ),
                ),
                verticalSpace(4),
                Shimmer.fromColors(
                  baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                  highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2.5,
                    height: 18,
                    decoration: BoxDecoration(
                      color: ClinicColor.grey,
                      borderRadius: BorderRadius.circular(36),
                    ),
                  ),
                ),
              ],
            ),
            trailing: Shimmer.fromColors(
              baseColor: ClinicColor.grey.withValues(alpha: 0.2),
              highlightColor: ClinicColor.border.withValues(alpha: 0.1),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ClinicColor.grey,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      );

  static Widget loadData(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: ClinicColor.primary,
                      strokeWidth: 2,
                    )),
                const SizedBox(width: 7),
                Text(
                  'Sedang memuat data..',
                  style: ClinicTextStyle.h5Regular()
                      .copyWith(color: ClinicColor.primary),
                ),
              ],
            )
          ],
        ),
      );

  static Widget noDataMore(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            'Tidak ada data lagi',
            style:
                ClinicTextStyle.h5Regular().copyWith(color: ClinicColor.grey),
          ),
        ]),
      );

  /// Shimmer loading card for grid layout (DoctorCardV2 style)
  static Widget shimmerCard(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: ClinicColor.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: ClinicColor.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header shimmer
            Shimmer.fromColors(
              baseColor: ClinicColor.grey.withValues(alpha: 0.2),
              highlightColor: ClinicColor.border.withValues(alpha: 0.1),
              child: Container(
                height: 100,
                color: ClinicColor.grey,
              ),
            ),
            // Content shimmer
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Shimmer.fromColors(
                    baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                    highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                    child: Container(
                      width: double.infinity,
                      height: 16,
                      decoration: BoxDecoration(
                        color: ClinicColor.grey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  verticalSpace(8),
                  // Specialization badge
                  Shimmer.fromColors(
                    baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                    highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                    child: Container(
                      width: 100,
                      height: 20,
                      decoration: BoxDecoration(
                        color: ClinicColor.grey,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  verticalSpace(12),
                  // Phone
                  Shimmer.fromColors(
                    baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                    highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                    child: Container(
                      width: 150,
                      height: 12,
                      decoration: BoxDecoration(
                        color: ClinicColor.grey,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  verticalSpace(6),
                  // Email
                  Shimmer.fromColors(
                    baseColor: ClinicColor.grey.withValues(alpha: 0.2),
                    highlightColor: ClinicColor.border.withValues(alpha: 0.1),
                    child: Container(
                      width: 180,
                      height: 12,
                      decoration: BoxDecoration(
                        color: ClinicColor.grey,
                        borderRadius: BorderRadius.circular(4),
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
