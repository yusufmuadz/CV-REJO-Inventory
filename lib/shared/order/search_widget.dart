import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/text_styles.dart';

class SharedSearchWidget extends StatelessWidget {
  final Widget? widgetDate;
  final VoidCallback? onTap;

  const SharedSearchWidget({super.key, this.widgetDate, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F8)),
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFFF0F3FF),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: const Color(0xFF524439),
            ),
            const SizedBox(width: 6),
            widgetDate ?? const SizedBox.shrink(),
            const Spacer(),
            Text(
              'Ubah Tanggal',
              style: TextStyles.basicTextStyle(
                fontSize: 16,
                fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF8A5012),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.edit_calendar_outlined,
              size: 18,
              color: Color(0xFF8A5012),
            ),
          ],
        ),
      ),
    );
  }
}
