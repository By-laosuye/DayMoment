import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/day_event.dart';
import 'lunar_date_picker.dart';
import 'wheel_time_picker.dart';

/// 自定义提醒弹窗：两种类型（按天数 / 指定日期时间）。
/// 传入 [existing] 时进入编辑模式，返回修改后的 Milestone。
class ReminderSheet extends StatefulWidget {
  final Milestone? existing;
  final String? eventTitle;
  final EventType? eventType;
  const ReminderSheet({
    super.key,
    this.existing,
    this.eventTitle,
    this.eventType,
  });

  static Future<Milestone?> show(
    BuildContext context, {
    Milestone? existing,
    String? eventTitle,
    EventType? eventType,
  }) =>
      showModalBottomSheet<Milestone>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.sheet,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
        ),
        builder: (_) => ReminderSheet(
          existing: existing,
          eventTitle: eventTitle,
          eventType: eventType,
        ),
      );

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  ReminderKind _kind = ReminderKind.byDays;
  ReminderUnit _unit = ReminderUnit.day;
  bool _advanceOn = true;          // 默认开启提前提醒（用户反馈：应提前提醒而非当天）
  int? _advanceDays;               // 提前天数；null=未选择（未输入目标数值前不高亮任何选项）
  final _daysCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  DateTime? _atDate;
  TimeOfDay _time = TimeOfDay.fromDateTime(DateTime.now());

  static const _advanceOptions = [1, 3, 7, 15];

  @override
  void initState() {
    super.initState();
    final m = widget.existing;
    if (m == null) return;
    // 编辑模式：回填已有提醒的全部配置
    _kind = m.kind;
    _unit = m.unit;
    _advanceOn = m.advanceDays > 0;
    _advanceDays = m.advanceDays > 0 ? m.advanceDays : 0;
    _atDate = m.atDate;
    _time = TimeOfDay(hour: m.hour ?? 8, minute: m.minute ?? 0);
    _messageCtrl.text = m.message;
    if (m.kind == ReminderKind.byDays) {
      _daysCtrl.text = m.days > 0 ? '${m.days}' : '';
    }
  }

  @override
  void dispose() {
    _daysCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  /// 目标数值输入变化：实时刷新预览；清空时取消提前天数选中，
  /// 首次输入有效数值时给出默认「提前3天」，避免「选中了却没有目标数值」的不一致状态。
  void _onDaysChanged(String text) {
    final value = int.tryParse(text.trim()) ?? 0;
    setState(() {
      if (value <= 0) {
        _advanceDays = null;
      } else {
        _advanceDays ??= 3;
      }
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final result = await showLunarDatePicker(
      context: context,
      initialDate: _atDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
      initialLunarMode: false,
      allowLunar: false,
    );
    if (result != null && mounted) setState(() => _atDate = result.date);
  }

  Future<void> _pickTime() async {
    final picked = await WheelTimePicker.show(context, _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _confirm() {
    if (_kind == ReminderKind.byDays) {
      // 选「当天」时目标数值无意义，固定按第 1 天（起始日）处理
      final sameDay = _advanceOn && _advanceDays == 0;
      final value = sameDay
          ? 1
          : (int.tryParse(_daysCtrl.text.trim()) ?? 0);
      if (value <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('请输入有效的${_unitLabel(_unit)}数')),
        );
        return;
      }
      if (_advanceOn && _advanceDays == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请选择提前提醒的天数')),
        );
        return;
      }
      Navigator.pop(context, Milestone(
        kind: ReminderKind.byDays,
        days: value,
        unit: _unit,
        advanceDays: _advanceOn ? (_advanceDays ?? 0) : 0,
        label: _buildLabel(value),
        message: _messageCtrl.text.trim(),
        hour: _time.hour,
        minute: _time.minute,
      ));
    } else {
      if (_atDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请选择提醒日期')),
        );
        return;
      }
      Navigator.pop(context, Milestone(
        kind: ReminderKind.byDate,
        atDate: _atDate,
        label: '${_atDate!.month}月${_atDate!.day}日',
        message: _messageCtrl.text.trim(),
        hour: _time.hour,
        minute: _time.minute,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          18, 0, 18, MediaQuery.of(context).viewInsets.bottom + 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.86),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Center(child: Container(width: 44, height: 5,
                  decoration: BoxDecoration(color: AppColors.apricot,
                      borderRadius: BorderRadius.circular(99)))),
                const SizedBox(height: 12),
                const Center(child: Text('自定义提醒',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                        color: AppColors.ink))),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _typeCard(ReminderKind.byDays, Icons.numbers_rounded,
                      '按时间提醒', '第 N 天 / 月 / 年')),
                  const SizedBox(width: 10),
                  Expanded(child: _typeCard(ReminderKind.byDate, Icons.calendar_month_rounded,
                      '指定日期时间', '某个具体时刻提醒')),
                ]),
                const SizedBox(height: 10),
                if (_kind == ReminderKind.byDays) ...[
                  _unitRow(),
                  // 「当天」提醒不需要目标数值，固定为第 1 天（起始日）
                  if (_advanceDays != 0)
                    _row('目标数值', '', () {}, editable: true,
                        hint: '＋ 输入${_unitLabel(_unit)}数'),
                  _advanceBox(),
                ] else
                  _row('提醒日期',
                      _atDate == null
                          ? '＋ 选择日期'
                          : '${_atDate!.year}年${_atDate!.month}月${_atDate!.day}日',
                      _pickDate),
                _row('提醒时间',
                    '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')} ›',
                    _pickTime),
                _messageRow(),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _btn('取消', false, () => Navigator.pop(context))),
                  const SizedBox(width: 10),
                  Expanded(child: _btn('添加提醒', true, _confirm)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _unitLabel(ReminderUnit u) => switch (u) {
        ReminderUnit.day => '天',
        ReminderUnit.month => '月',
        ReminderUnit.year => '年',
      };

  String _buildLabel(int value) => switch (_unit) {
        ReminderUnit.day => value == 1 ? '当天' : '第$value天',
        ReminderUnit.month => '$value个月',
        ReminderUnit.year => value == 1 ? '一周年' : '$value周年',
      };

  /// 智能默认文案：正向计时用「快到X了」，倒计时用「X要到了」
  String _suggestMessage() {
    final raw = int.tryParse(_daysCtrl.text.trim()) ?? 0;
    final value = _advanceDays == 0 || raw <= 0 ? 1 : raw;
    final node = _kind == ReminderKind.byDate
        ? (_atDate == null ? '指定日期' : '${_atDate!.month}月${_atDate!.day}日')
        : _buildLabel(value);
    if (_kind == ReminderKind.byDate) return '$node到了';
    return widget.eventType == EventType.countUp ? '快到$node了' : '$node要到了';
  }

  /// 自定义提醒文案（留空则使用上方智能默认）
  Widget _messageRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: AppColors.paper2,
            borderRadius: BorderRadius.circular(AppShadows.innerRadius)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('提醒文案', style: TextStyle(fontSize: 13, color: AppColors.ink)),
          const SizedBox(height: 4),
          TextField(
            controller: _messageCtrl,
            decoration: InputDecoration(
              hintText: '默认：${_suggestMessage()}',
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(fontSize: 12.5, color: AppColors.orangeDark),
          ),
          const SizedBox(height: 2),
          Text('留空使用默认文案，提前提醒会自动追加「还有 N 天」',
              style: TextStyle(fontSize: 10, color: AppColors.inkMuted)),
        ]),
      ),
    );
  }

  Widget _typeCard(ReminderKind kind, IconData icon, String title, String sub) {
    final on = _kind == kind;
    return GestureDetector(
      onTap: () => setState(() => _kind = kind),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: on ? AppColors.primarySoft : AppColors.paper2,
          borderRadius: BorderRadius.circular(AppShadows.innerRadius),
          border: Border.all(color: on ? AppColors.orange : Colors.transparent, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 34, height: 34,
              decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppShadows.small),
              child: Icon(icon, size: 18, color: AppColors.orangeDark)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                color: AppColors.ink)),
            const SizedBox(height: 3),
            Text(sub, style: const TextStyle(fontSize: 10, color: AppColors.inkMuted)),
          ],
        ),
      ),
    );
  }

  /// 提前提醒（默认开启，提前 N 天每天提醒，目标当天不提醒）
  Widget _advanceBox() {
    final rawValue = int.tryParse(_daysCtrl.text.trim()) ?? 0;
    // 选「当天」时按第 1 天处理，无需填写目标数值
    final value = _advanceDays == 0 ? 1 : rawValue;
    final timeStr = '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFFFFF6EA), Color(0xFFFCE8D2)]),
          borderRadius: BorderRadius.circular(AppShadows.innerRadius),
          border: Border.all(color: AppColors.apricot, width: 1.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.alarm_rounded, size: 18, color: AppColors.orangeDark),
            const SizedBox(width: 7),
            const Text('提前提醒',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
                    color: AppColors.ink)),
            const Spacer(),
            SizedBox(width: 42, height: 24,
              child: Switch(
                value: _advanceOn,
                onChanged: (v) => setState(() => _advanceOn = v),
              )),
          ]),
          if (_advanceOn) ...[
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _chip('当天', 0)),
              for (final d in _advanceOptions)
                Expanded(child: _chip('提前$d天', d)),
            ]),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(200),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cream, width: 1.2),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.event_note_rounded, size: 14,
                      color: AppColors.orangeDark),
                  const SizedBox(width: 5),
                  const Text('提醒预览',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                          color: AppColors.orangeDark)),
                ]),
                const SizedBox(height: 6),
                Text(_previewText(value, timeStr),
                    style: TextStyle(fontSize: 11.5, height: 1.5,
                      fontWeight: FontWeight.w600, color: AppColors.ink)),
                const SizedBox(height: 4),
                const Text('目标当天不再提醒，避免重复打扰',
                    style: TextStyle(fontSize: 10.5, color: AppColors.inkMuted)),
              ]),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('仅在目标当天提醒一次',
                  style: TextStyle(fontSize: 11, color: AppColors.inkMuted)),
            ),
        ]),
      ),
    );
  }

  String _previewText(int value, String timeStr) {
    if (value <= 0) return '请先输入目标数值，查看提醒安排';
    final label = _buildLabel(value);
    final advance = _advanceDays;
    if (advance == null) return '请选择提前提醒的天数，查看提醒安排';
    if (advance <= 0) {
      return '仅在$label $timeStr 提醒一次';
    }
    final start = value - advance;
    final end = value - 1;
    // 提前天数可能大于目标数值，此时日期落在起始日之前，用「起始日前 N 天」表述
    String dayText(int n) => n >= 1 ? '第 $n 天' : '起始日前 ${1 - n} 天';
    return '提前 $advance 天开始提醒：\n'
        '${dayText(start)}起每天 $timeStr 各提醒一次，\n'
        '直到${dayText(end)}，共 $advance 次；\n'
        '$label不再提醒';
  }

  Widget _chip(String label, int days) {
    final on = _advanceDays == days;
    return GestureDetector(
      onTap: () => setState(() {
        _advanceDays = days;
        // 选中任一提前选项时回填数值（当天按第 1 天），避免数值留空导致预览无法生成
        if (_daysCtrl.text.trim().isEmpty) {
          _daysCtrl.text = days == 0 ? '1' : '$days';
        }
      }),
      child: AnimatedContainer(
        height: 34,
        alignment: Alignment.center,
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          gradient: on
              ? const LinearGradient(colors: [AppColors.cream, AppColors.orange])
              : null,
          color: on ? null : Colors.white,
          borderRadius: BorderRadius.circular(AppShadows.pill),
          boxShadow: on ? AppShadows.small : null,
          border: Border.all(color: on ? AppColors.orange : AppColors.divider),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: on ? Colors.white : AppColors.inkSub)),
        ),
      ),
    );
  }

  /// 天/月/年 单位切换（小胶囊选项卡）
  Widget _unitRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: AppColors.paper2,
            borderRadius: BorderRadius.circular(AppShadows.innerRadius)),
        child: Row(children: [
          const Text('提醒单位', style: TextStyle(fontSize: 13, color: AppColors.ink)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: AppColors.bgDeep,
                borderRadius: BorderRadius.circular(AppShadows.pill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final u in ReminderUnit.values)
                GestureDetector(
                  onTap: () => setState(() {
                    _unit = u;
                    _daysCtrl.clear();
                    _advanceDays = null;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _unit == u ? AppColors.paper : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppShadows.pill),
                      boxShadow: _unit == u ? AppShadows.small : null,
                    ),
                    child: Text(_unitLabel(u), style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700,
                      fontVariations: [FontVariation('wght', _unit == u ? 650 : 450)],
                      color: _unit == u ? AppColors.orangeDark : AppColors.inkMuted)),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _row(String key, String value, VoidCallback onTap,
      {bool editable = false, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(color: AppColors.paper2,
              borderRadius: BorderRadius.circular(AppShadows.innerRadius)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(key, style: const TextStyle(fontSize: 13, color: AppColors.ink)),
              editable
                  ? SizedBox(width: 120, child: TextField(
                      controller: _daysCtrl,
                      onChanged: _onDaysChanged,
                      textAlign: TextAlign.end,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: hint ?? value, border: InputBorder.none,
                        isDense: true, contentPadding: EdgeInsets.zero),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                          color: AppColors.orangeDark)))
                  : Text(value, style: const TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w700, color: AppColors.orangeDark)),
            ],
          ),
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
            height: 44, alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary ? null : AppColors.bgDeep,
              gradient: primary ? const LinearGradient(
                  colors: [AppColors.cream, AppColors.orange]) : null,
              borderRadius: BorderRadius.circular(AppShadows.pill),
              boxShadow: primary ? AppShadows.fab : null),
            child: Text(label, style: TextStyle(fontSize: 14,
                fontWeight: FontWeight.w700,
                color: primary ? Colors.white : AppColors.inkSub)),
          ),
        ),
      );
}
