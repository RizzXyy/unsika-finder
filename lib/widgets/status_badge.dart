import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/lost_item.dart';

/// Badge status laporan: Selesai, Ditemukan, atau Hilang
class StatusBadge extends StatelessWidget {
  final LostItem item;
  final bool large;

  const StatusBadge({
    super.key,
    required this.item,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;

    if (item.isResolved) {
      bg = AppColors.resolvedBg;
      fg = AppColors.resolvedFg;
    } else if (item.found) {
      bg = AppColors.foundBg;
      fg = AppColors.foundFg;
    } else {
      bg = AppColors.lostBg;
      fg = AppColors.lostFg;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 9,
        vertical: large ? 5 : 3.5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: large ? 7 : 6,
            height: large ? 7 : 6,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            item.statusLabel,
            style: TextStyle(
              fontSize: large ? 12 : 10.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
