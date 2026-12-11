import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EmptyStateCard extends StatelessWidget {
  final String message;
  final VoidCallback? onTap;
  final TextAlign textAlign;

  const EmptyStateCard({
    super.key,
    required this.message,
    this.onTap,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        message,
        textAlign: textAlign,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
    );

    if (onTap == null) return content;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: content,
    );
  }
}