import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ActionIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  const ActionIconButton({
    super.key,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  const ActionIconButton.edit({super.key, required this.onTap})
    : icon = Icons.edit_outlined,
      color = AppColors.primary,
      backgroundColor = AppColors.surfaceLight;

  const ActionIconButton.delete({super.key, required this.onTap})
    : icon = Icons.delete_outline_rounded,
      color = Colors.white,
      backgroundColor = AppColors.danger;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}