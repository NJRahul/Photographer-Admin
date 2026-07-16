import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final BookingStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }

  String get _label {
    switch (status) {
      case BookingStatus.requested:  return 'Pending';
      case BookingStatus.accepted:   return 'Accepted';
      case BookingStatus.confirmed:  return 'Open';
      case BookingStatus.started:    return 'In Progress';
      case BookingStatus.completed:  return 'Completed';
      case BookingStatus.cancelled:  return 'Cancelled';
      case BookingStatus.rejected:   return 'Rejected';
    }
  }

  Color get _color {
    switch (status) {
      case BookingStatus.requested:  return AppColors.statusPending;
      case BookingStatus.accepted:   return AppColors.statusAccepted;
      case BookingStatus.confirmed:  return AppColors.statusOpen;
      case BookingStatus.started:    return AppColors.statusStarted;
      case BookingStatus.completed:  return AppColors.statusCompleted;
      case BookingStatus.cancelled:  return AppColors.statusCancelled;
      case BookingStatus.rejected:   return AppColors.statusRejected;
    }
  }
}
