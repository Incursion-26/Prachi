import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.verified_user_outlined,
        color: Colors.white,
        size: size * 0.54,
      ),
    );
  }
}
