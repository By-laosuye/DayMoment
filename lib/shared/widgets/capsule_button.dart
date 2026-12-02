import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class CapsuleButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool outlined;
  final bool expanded;

  const CapsuleButton({
    super.key, required this.label, required this.onTap,
    this.outlined = false, this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: Alignment.center,
      decoration: outlined
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(AppShadows.pill),
              border: Border.all(color: AppColors.divider, width: 1.5),
              color: AppColors.paperOf(context),
            )
          : BoxDecoration(
              borderRadius: BorderRadius.circular(AppShadows.pill),
              gradient: const LinearGradient(
                colors: [AppColors.cream, AppColors.orange],
              ),
              boxShadow: AppShadows.fab,
            ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: outlined ? AppColors.inkOf(context) : Colors.white,
        ),
      ),
    );
    return SizedBox(
      width: expanded ? double.infinity : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppShadows.pill),
          child: content,
        ),
      ),
    );
  }
}
