import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class UnderlineField extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;

  const UnderlineField({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.dividerOf(context))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(
                fontSize: 11, color: AppColors.mutedOf(context))),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600,
                color: AppColors.inkOf(context))),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.lunarBgOf(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w600,
                      color: AppColors.lunarInk),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}
