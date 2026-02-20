// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

import '../misc/clinic_color.dart';
import '../misc/clinic_textstyle.dart';

class MenuCard extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onTap;
  const MenuCard({
    super.key,
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: ClinicColor.primary.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: ClinicColor.primary),
          color: ClinicColor.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              flex: 2,
              child: FadeInImage(
                placeholder:
                    const AssetImage('assets/images/img_placeholder.png'),
                image: AssetImage(iconPath),
                fit: BoxFit.contain,
                fadeInDuration: const Duration(milliseconds: 300),
                fadeOutDuration: const Duration(milliseconds: 300),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              flex: 1,
              child: Text(
                label,
                style: ClinicTextStyle.h6Bold(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
