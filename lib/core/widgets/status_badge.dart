import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/item_model.dart';

class StatusBadge extends StatelessWidget {
  final ItemStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    switch (status) {
      case ItemStatus.lost:
        badgeColor = const Color(0xFFE53935);
        break;
      case ItemStatus.found:
        badgeColor = const Color(0xFF43A047);
        break;
      case ItemStatus.returned:
        badgeColor = const Color(0xFF757575);
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: badgeColor, width: 1.w),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: TextStyle(
          color: badgeColor,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
