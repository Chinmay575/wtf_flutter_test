import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTextStyles {
  static const h1        = TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.grey900, height: 1.3);
  static const h2        = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.grey900, height: 1.3);
  static const body      = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.grey900, height: 1.5);
  static const bodySmall = TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.grey600, height: 1.4);
  static const label     = TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.grey900);
  static const caption   = TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.grey400);
}
