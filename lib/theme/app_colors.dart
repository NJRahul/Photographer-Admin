import 'package:flutter/material.dart';

class AppColors {
  static const primary     = Color(0xFF3E93E8);
  static const primaryDark = Color(0xFF2563B0);
  static const background  = Color(0xFFF5F5F5);
  static const white       = Color(0xFFFFFFFF);
  static const error       = Color(0xFFEF4444);

  static const text151     = Color(0xFF151515);
  static const text2c      = Color(0xFF2C2C2C);
  static const text5a      = Color(0xFF5A5A5A);
  static const text84      = Color(0xFF848484);
  static const textHint    = Color(0xFFE7E7E7);

  static const badgeBg     = Color(0xFFE3EFFB);
  static const badgeText   = Color(0xFF3E93E8);

  static const inputBorder = Color(0xFFE7E7E7);
  static const divider     = Color(0xFFE8E8E8);

  // Legacy aliases kept for any widgets that reference them
  static const textPrimary   = text2c;
  static const textSecondary = text5a;
  static const textHintColor = text84;
  static const sectionBg     = background;

  // Studio-specific colours
  static const headerBg    = Color(0xFF3E93E8);
  static const cardBorder  = Color(0xFFE8E8E8);
  static const acceptGreen = Color(0xFF22C55E);
  static const rejectRed   = Color(0xFFEF4444);
  static const logoutRed   = Color(0xFFEF4444);
  static const navInactive = Color(0xFF9CA3AF);
  static const buttonGreen = Color(0xFF22C55E);

  // Status badge colours
  static const statusPending   = Color(0xFFF59E0B);
  static const statusAccepted  = Color(0xFF3E93E8);
  static const statusOpen      = Color(0xFF22C55E);
  static const statusStarted   = Color(0xFF8B5CF6);
  static const statusCompleted = Color(0xFF6B7280);
  static const statusCancelled = Color(0xFF9CA3AF);
  static const statusRejected  = Color(0xFFEF4444);
  // legacy alias
  static const statusConfirmed = statusOpen;
}
