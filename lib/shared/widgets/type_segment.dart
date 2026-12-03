import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// 柔和胶囊分段控件（正向计时/倒计时、阳历/农历共用）。
class TypeSegment extends StatelessWidget {
  final bool isCountUp;
  final ValueChanged<bool> onChanged;
  /// 第二组（农历=true）用 isLunar 语义；通过 [labels] 自定义文案
  final String labelTrue;
  final String labelFalse;
  /// 生日模式下锁定为倒计时（false），正向计时不可点。
  final bool enabled;

  const TypeSegment({
    super.key,
    required this.isCountUp,
    required this.onChanged,
    this.labelTrue = '正向计时',
    this.labelFalse = '倒计时',
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.bgDeep,
          borderRadius: BorderRadius.circular(AppShadows.pill),
        ),
        child: Row(
          children: [
            _item(labelTrue, true),
            _item(labelFalse, false),
          ],
        ),
      );

  Widget _item(String label, bool value) {
    final selected = isCountUp == value;
    final disabled = !enabled && value == true;
    return Expanded(
      child: GestureDetector(
        behavior: disabled ? HitTestBehavior.deferToChild : HitTestBehavior.opaque,
        onTap: disabled ? null : () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.paper : Colors.transparent,
            borderRadius: BorderRadius.circular(AppShadows.pill),
            boxShadow: selected ? AppShadows.small : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontVariations: [FontVariation('wght', selected ? 650 : 450)],
              color: disabled
                  ? AppColors.inkMuted.withOpacity(0.45)
                  : selected
                      ? AppColors.orangeDark
                      : AppColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
