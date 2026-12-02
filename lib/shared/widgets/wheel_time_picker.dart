import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// 柔和滚轮时间选择器：抛弃圆形表盘，用 Cupertino 滚轮实现，
/// 选中行有圆角高亮轨道，与奶油轻拟物风格统一。
class WheelTimePicker extends StatefulWidget {
  final TimeOfDay initial;
  const WheelTimePicker({super.key, required this.initial});

  static Future<TimeOfDay?> show(BuildContext context, TimeOfDay initial) =>
      showModalBottomSheet<TimeOfDay>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.sheet,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
        ),
        builder: (_) => WheelTimePicker(initial: initial),
      );

  @override
  State<WheelTimePicker> createState() => _WheelTimePickerState();
}

class _WheelTimePickerState extends State<WheelTimePicker> {
  late final FixedExtentScrollController _hourCtrl;
  late final FixedExtentScrollController _minCtrl;

  @override
  void initState() {
    super.initState();
    _hourCtrl = FixedExtentScrollController(initialItem: widget.initial.hour);
    _minCtrl = FixedExtentScrollController(initialItem: widget.initial.minute);
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 48, height: 5,
              decoration: BoxDecoration(
                color: AppColors.apricot,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 18),
            const Text('选择提醒时间',
                style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
            const SizedBox(height: 16),
            Stack(
              alignment: Alignment.center,
              children: [
                // 圆角高亮选中轨道
                Container(
                  height: 52,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.apricot, width: 1.2),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _wheel(_hourCtrl, 24, (i) => '$i'.padLeft(2, '0')),
                    const Text(':', style: TextStyle(
                      fontSize: 30, color: AppColors.orangeDark)),
                    _wheel(_minCtrl, 60, (i) => '$i'.padLeft(2, '0')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('轻轻滑动，选择小时与分钟',
                style: TextStyle(fontSize: 11.5, color: AppColors.inkMuted)),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: _btn('取消', false, () => Navigator.pop(context))),
                const SizedBox(width: 12),
                Expanded(child: _btn('确定', true, () {
                  Navigator.pop(context, TimeOfDay(
                    hour: _hourCtrl.selectedItem % 24,
                    minute: _minCtrl.selectedItem % 60,
                  ));
                })),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _wheel(FixedExtentScrollController ctrl, int count,
      String Function(int) format) {
    return SizedBox(
      width: 92,
      height: 200,
      child: ListWheelScrollView.useDelegate(
        controller: ctrl,
        itemExtent: 52,
        diameterRatio: 2.4,
        squeeze: 1.0,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (_) => setState(() {}),
        childDelegate: ListWheelChildLoopingListDelegate(
          children: List.generate(count, (i) => Center(
            child: Text(
              format(i),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.inkSub,
              ),
            ),
          )),
        ),
      ),
    );
  }

  Widget _btn(String label, bool primary, VoidCallback onTap) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppShadows.pill),
          child: Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary ? null : AppColors.bgDeep,
              gradient: primary
                  ? const LinearGradient(
                      colors: [AppColors.cream, AppColors.orange])
                  : null,
              borderRadius: BorderRadius.circular(AppShadows.pill),
              boxShadow: primary ? AppShadows.fab : null,
            ),
            child: Text(label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: primary ? Colors.white : AppColors.inkSub)),
          ),
        ),
      );
}
