// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

import '../misc/clinic_color.dart';
import '../misc/clinic_textstyle.dart';

class ClinicInformationCard extends StatelessWidget {
  final String iconPath;
  final String title;
  final String qty;
  const ClinicInformationCard({
    super.key,
    required this.iconPath,
    required this.title,
    required this.qty,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            width: 70,
            decoration: BoxDecoration(
                color: ClinicColor.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                )),
            child: FadeInImage(
              placeholder:
                  const AssetImage('assets/images/img_placeholder.png'),
              image: AssetImage(iconPath),
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ClinicColor.primary.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: ClinicTextStyle.h5Medium(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    qty,
                    style: ClinicTextStyle.h4Bold().copyWith(
                      fontSize: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
