import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class InnerPageHeader extends StatelessWidget {
  final String title;
  final bool showBack;
  const InnerPageHeader({super.key, required this.title, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.headerBg,
      padding: EdgeInsets.fromLTRB(
          showBack ? 4 : 20, MediaQuery.of(context).padding.top + 16, 20, 16),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}
