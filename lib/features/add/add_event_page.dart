import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/lunar_utils.dart';
import '../../data/models/day_event.dart';
import '../../providers/event_providers.dart';
import '../../providers/service_providers.dart';
import '../../providers/settings_providers.dart';
import '../../services/widget_bridge.dart';
import '../../shared/widgets/capsule_button.dart';
import '../../shared/widgets/lunar_date_picker.dart';
import '../../shared/widgets/reminder_sheet.dart';
import '../../shared/widgets/type_segment.dart';
import '../../shared/widgets/underline_field.dart';
import '../../shared/widgets/wood_background.dart';

class AddEventPage extends ConsumerStatefulWidget {
  final int? eventId;
  const AddEventPage({super.key, this.eventId});

  @override
  ConsumerState<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends ConsumerState<AddEventPage> {
  final _titleCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DayEvent? _existing;
  DateTime _date = DateTime.now();
  bool _isCountUp = true;
  bool _isLunar = false;
  bool _isBirthday = false;
  String? _bgPath;
  bool _remindEnabled = false;
  bool _pinned = false;
  bool _showInWidget = false;
  List<Milestone> _milestones = defaultMilestones();

  bool get _editing => widget.eventId != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      final event = ref.read(eventByIdProvider(widget.eventId!));
      if (event != null) {
        _existing = event;
        _titleCtrl.text = event.title;
        _noteCtrl.text = event.note ?? '';
        _date = event.targetDate;
        _isCountUp = event.type == EventType.countUp;
        _isLunar = event.isLunar;
        _isBirthday = event.isBirthday;
        _bgPath = event.bgImagePath;
        _pinned = event.pinned;
        _showInWidget = event.showInWidget;
        _milestones = event.milestones;
        _remindEnabled = _milestones.isNotEmpty;
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final result = await showLunarDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
      initialLunarMode: _isLunar,
      allowLunar: ref.read(showLunarProvider),
    );
    if (result != null && mounted) {
      setState(() {
        _date = result.date;
        _isLunar = result.isLunar;
      });
    }
  }

  Future<void> _pickBg() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null && mounted) setState(() => _bgPath = picked.path);
  }

  Future<void> _addReminder({int? index}) async {
    final editing = index == null ? null : _milestones[index];
    final m = await ReminderSheet.show(
      context,
      existing: editing,
      eventTitle: _titleCtrl.text.trim(),
      eventType: _isCountUp ? EventType.countUp : EventType.countdown,
    );
    if (m != null && mounted) {
      setState(() {
        if (index == null) {
          _milestones.add(m);
        } else {
          _milestones[index] = m;
        }
        _remindEnabled = true;
      });
    }
  }

  /// 生日模式开关：只取月日为模板，按当前时间逐年循环。
  /// 开启后强制倒计时，并显示今年对应的公历日期预览。
  Widget _birthdaySwitch() {
    final preview = _isBirthday
        ? birthdayTargetDate(_date, _isLunar)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(Icons.cake_rounded, size: 19, color: AppColors.orangeDark),
              const SizedBox(width: 8),
              const _GroupLabel('生日模式'),
            ]),
            SizedBox(
              width: 46, height: 26,
              child: Switch(
                value: _isBirthday,
                onChanged: (v) => setState(() {
                  _isBirthday = v;
                  if (v) _isCountUp = false;
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '只取月日，按当前年份自动换算，过了自动滚到明年',
          style: TextStyle(fontSize: 11, color: AppColors.mutedOf(context)),
        ),
        if (_isBirthday && preview != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '今年对应阳历：${preview.year}年${preview.month}月${preview.day}日',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.orangeDark,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入纪念日名称')),
      );
      return;
    }

    final event = _existing ?? DayEvent();
    event
      ..title = title
      ..targetDate = _date
      ..type = _isBirthday ? EventType.countdown
          : (_isCountUp ? EventType.countUp : EventType.countdown)
      ..repeat = RepeatMode.yearly
      ..isLunar = _isLunar
      ..isBirthday = _isBirthday
      ..createdAt = _existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch
      ..note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim()
      ..bgImagePath = _bgPath
      ..pinned = _pinned
      ..showInWidget = _showInWidget
      ..milestones = _remindEnabled ? _milestones : <Milestone>[];

    final repo = ref.read(repositoryProvider);
    final id = await repo.save(event);

    try {
      await ref.read(widgetSyncProvider)(ref);
    } catch (e) {
      debugPrint('组件同步失败：$e');
    }

    final notifications = ref.read(notificationServiceProvider);
    var permissionOk = true;
    var scheduled = 0;
    try {
      // 取消主事件重复提醒（兼容旧逻辑）
      await notifications.cancel(id);
      // 取消该事件所有里程碑槽位：提前提醒会为同一节点安排多个通知
      // ID 规则：id*1000 + milestoneIndex*100 + dateIndex
      const maxMilestoneSlots = 10;
      const maxAdvanceSlots = 20;
      await Future.wait([
        for (var i = 0; i < maxMilestoneSlots; i++)
          for (var j = 0; j < maxAdvanceSlots; j++)
            notifications.cancel(id * 1000 + i * 100 + j),
      ]);
      // 「通知提醒」总开关关闭时不安排任何提醒（旧的已取消）
      if (_remindEnabled && ref.read(notifyProvider)) {
        permissionOk = await notifications.ensurePermission();
        if (permissionOk) {
          for (var i = 0; i < _milestones.length && i < maxMilestoneSlots; i++) {
            final m = _milestones[i];
            if (!m.enabled) continue;
            final base = _isBirthday
                ? currentTargetDate(event)
                : _date;
            final dates = m.reminderDates(base);
            if (dates.isEmpty) continue;
            final ids = [
              for (var j = 0; j < dates.length && j < maxAdvanceSlots; j++)
                id * 1000 + i * 100 + j,
            ];
            scheduled += await notifications.scheduleMilestone(
              ids: ids,
              title: title,
              dates: dates.sublist(0, ids.length),
              time: TimeOfDay(hour: m.hour ?? 8, minute: m.minute ?? 0),
              label: m.label.isEmpty ? m.describe() : m.label,
              bodies: m.reminderBodies(
                title,
                type: _isBirthday ? EventType.countdown
                    : (_isCountUp ? EventType.countUp : EventType.countdown),
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('提醒安排失败：$e');
    }

    if (mounted) {
      if (_remindEnabled && ref.read(notifyProvider) && !permissionOk) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('提醒已保存，但系统通知权限未开启，请在系统设置中允许 DayMoment 发送通知'),
            duration: Duration(seconds: 4),
          ),
        );
      } else if (_remindEnabled && ref.read(notifyProvider) && scheduled == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('提醒已保存，但所选提醒日期均已过期，未安排通知'),
            duration: Duration(seconds: 3),
          ),
        );
      }
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _date;
    final dateText = _isLunar ? toLunarText(d) : solarFullText(d);
    // 「农历显示」关闭时，新增记录仅支持阳历；已有农历记录编辑时仍可见切换项
    final allowLunar = ref.watch(showLunarProvider) || _isLunar;
    return Scaffold(
      body: WoodBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(children: [
                _circleBtn(Icons.arrow_back_ios_new,
                  () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },),
                const SizedBox(width: 16),
                Text(_editing ? '编辑纪念日' : '新增纪念日',
                    style: const TextStyle(fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  const SizedBox(height: 6),
                  _panel(children: [
                    _field('纪念日名称',
                      child: TextField(
                        controller: _titleCtrl,
                        style: const TextStyle(fontSize: 16,
                          fontWeight: FontWeight.w500,
                          fontVariations: [FontVariation('wght', 550)]),
                        decoration: const InputDecoration(
                          border: InputBorder.none, isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: '输入纪念日名称',
                          hintStyle: TextStyle(color: AppColors.inkMuted,
                            fontSize: 16)),
                      ),
                    ),
                    // 第一组选项卡：计时方式
                    const SizedBox(height: 16),
                    const _GroupLabel('计时方式'),
                    TypeSegment(
                      isCountUp: _isCountUp,
                      onChanged: (v) => setState(() {
                        _isCountUp = v;
                        // 生日模式只用于倒计时，切到正向计时时自动关闭
                        if (v) _isBirthday = false;
                      }),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  // 第二组选项卡：日期类型（与上一组卡片左右对齐）
                  _panel(children: [
                    const _GroupLabel('日期类型'),
                    if (allowLunar)
                      TypeSegment(
                        isCountUp: _isLunar,
                        labelTrue: '农历',
                        labelFalse: '阳历',
                        onChanged: (v) => setState(() => _isLunar = v),
                      )
                    else
                      const Text('阳历（农历显示已在设置中关闭）',
                          style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
                    const SizedBox(height: 6),
                    UnderlineField(label: '日期', value: dateText,
                      onTap: _pickDate),
                    // 生日模式只对倒计时有意义，正向计时不显示
                    if (!_isCountUp) ...[
                      const SizedBox(height: 14),
                      _birthdaySwitch(),
                    ],
                  ]),
                  const SizedBox(height: 14),
                  _panel(children: [
                    const _GroupLabel('卡片背景图'),
                    const SizedBox(height: 10),
                    Row(children: [
                      GestureDetector(
                        onTap: _pickBg,
                        child: Container(
                          width: 62, height: 62,
                          decoration: BoxDecoration(
                            color: AppColors.bgDeep,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.apricot, width: 1.5),
                            image: _bgPath != null
                                ? DecorationImage(
                                    image: FileImage(io.File(_bgPath!)),
                                    fit: BoxFit.cover)
                                : null,
                          ),
                          child: _bgPath == null
                              ? const Icon(Icons.add_photo_alternate_rounded,
                                  size: 24, color: AppColors.orange)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_bgPath == null ? '选择图片' : '已设置卡片背景图',
                              style: const TextStyle(fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink)),
                          const SizedBox(height: 4),
                          Text('为这条纪念日单独设置背景',
                              style: TextStyle(fontSize: 11,
                                color: AppColors.mutedOf(context))),
                        ],
                      )),
                      if (_bgPath != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          color: AppColors.inkMuted,
                          onPressed: () => setState(() => _bgPath = null),
                        ),
                    ]),
                  ]),
                  const SizedBox(height: 14),
                  // 置顶选项（显式放出来）
                  _panel(children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Icon(Icons.push_pin_rounded, size: 20,
                              color: AppColors.orangeDark),
                          const SizedBox(width: 8),
                          const _GroupLabel('置顶这条纪念日'),
                        ]),
                        SizedBox(
                          width: 46, height: 26,
                          child: Switch(
                            value: _pinned,
                            onChanged: (v) => setState(() => _pinned = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('置顶后会在首页最前面显示',
                        style: TextStyle(fontSize: 11,
                          color: AppColors.mutedOf(context))),
                  ]),
                  const SizedBox(height: 14),
                  // 桌面组件展示选项（全局最多一个）
                  _panel(children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Icon(Icons.widgets_rounded, size: 20,
                              color: AppColors.orangeDark),
                          const SizedBox(width: 8),
                          const _GroupLabel('展示在桌面组件'),
                        ]),
                        SizedBox(
                          width: 46, height: 26,
                          child: Switch(
                            value: _showInWidget,
                            onChanged: (v) => setState(() => _showInWidget = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('开启后该日子会显示在桌面小组件（同时只能展示一个，'
                        '开启新的会自动替换旧的）',
                        style: TextStyle(fontSize: 11,
                          color: AppColors.mutedOf(context))),
                  ]),
                  const SizedBox(height: 14),
                  _panel(children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const _GroupLabel('自定义提醒'),
                        SizedBox(
                          width: 46, height: 26,
                          child: Switch(
                            value: _remindEnabled,
                            onChanged: (v) => setState(() {
                              _remindEnabled = v;
                              if (!v) _milestones.clear();
                            }),
                          ),
                        ),
                      ],
                    ),
                    if (_remindEnabled) ...[
                      const SizedBox(height: 8),
                      for (var i = 0; i < _milestones.length; i++)
                        _reminderRow(i, _milestones[i]),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _addReminder,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(16)),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_rounded, size: 18,
                                  color: AppColors.orangeDark),
                              SizedBox(width: 6),
                              Text('添加提醒',
                                  style: TextStyle(fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.orangeDark)),
                            ],
                          ),
                        ),
                      ),
                      if (_milestones.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Center(child: Text('还没有提醒，点上方添加',
                              style: TextStyle(fontSize: 11,
                                color: AppColors.mutedOf(context)))),
                        ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('开启后可添加多个提醒节点',
                            style: TextStyle(fontSize: 11,
                              color: AppColors.mutedOf(context))),
                      ),
                  ]),
                  const SizedBox(height: 14),
                  _panel(children: [
                    _field('备注',
                      child: TextField(
                        controller: _noteCtrl,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 15,
                          fontVariations: [FontVariation('wght', 500)]),
                        decoration: const InputDecoration(
                          border: InputBorder.none, isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: '写下此刻的心情…',
                          hintStyle: TextStyle(color: AppColors.inkMuted,
                            fontSize: 15)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  CapsuleButton(label: '保存', onTap: _save, expanded: true),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppShadows.small,
            ),
            child: Icon(icon, size: 20, color: AppColors.ink),
          ),
        ),
      );

  Widget _panel({required List<Widget> children}) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.paperOf(context),
          borderRadius: BorderRadius.circular(AppShadows.cardRadius),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      );

  Widget _field(String label, {required Widget child}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11,
            color: AppColors.mutedOf(context))),
          const SizedBox(height: 4),
          child,
          const SizedBox(height: 6),
          Divider(height: 1, color: AppColors.dividerOf(context)),
        ],
      );

  Widget _reminderRow(int index, Milestone m) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.dividerOf(context))),
        ),
        child: Row(children: [
          Container(
            width: 34, height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12)),
            child: Icon(
              m.kind == ReminderKind.byDays
                  ? Icons.numbers_rounded
                  : Icons.calendar_month_rounded,
              size: 17, color: AppColors.orangeDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => _addReminder(index: index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.label.isEmpty ? m.describe() : m.label,
                      style: const TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w700, color: AppColors.ink)),
                  const SizedBox(height: 3),
                  Text('${m.describe()} · ${m.advanceText()} · ${(m.hour ?? 8).toString().padLeft(2, '0')}:${(m.minute ?? 0).toString().padLeft(2, '0')}',
                      style: TextStyle(fontSize: 10.5,
                        color: AppColors.mutedOf(context))),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 38, height: 22,
            child: Switch(
              value: m.enabled,
              onChanged: (v) => setState(
                  () => _milestones[index] = m.copyWith(enabled: v)),
            ),
          ),
          const SizedBox(width: 14),
          // 编辑/删除收成一组紧凑按钮，与开关留出间距，避免挤在一起
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: AppColors.paper2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _miniIcon(Icons.edit_outlined, AppColors.orangeDark,
                  '编辑提醒', () => _addReminder(index: index)),
              _miniIcon(Icons.delete_outline, AppColors.danger,
                  '删除提醒', () => setState(() => _milestones.removeAt(index))),
            ]),
          ),
        ]),
      );

  Widget _miniIcon(IconData icon, Color color, String tip, VoidCallback onTap) =>
      Tooltip(
        message: tip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 28, height: 28,
            alignment: Alignment.center,
            child: Icon(icon, size: 16, color: color),
          ),
        ),
      );
}

class _GroupLabel extends StatelessWidget {
  final String text;
  const _GroupLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text.toUpperCase(),
            style: TextStyle(fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: AppColors.mutedOf(context))),
      );
}
