import 'package:flutter/material.dart';
import 'package:lunar/lunar.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/lunar_utils.dart';

/// 日期选择结果：公历日期 + 用户当前选择的历法模式
class LunarDateResult {
  final DateTime date;
  final bool isLunar;

  const LunarDateResult({required this.date, required this.isLunar});
}

/// Material 底部弹窗：全中文阳历 / 农历日期选择器
Future<LunarDateResult?> showLunarDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  bool initialLunarMode = false,
}) {
  return showModalBottomSheet<LunarDateResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _DateSheet(
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(1970),
      lastDate: lastDate ?? DateTime(2100, 12, 31),
      initialLunarMode: initialLunarMode,
    ),
  );
}

class _DateSheet extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool initialLunarMode;

  const _DateSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.initialLunarMode,
  });

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _CellData {
  final DateTime? date;
  final String text;
  final bool blank;
  final bool weekend;
  final bool selected;
  final bool today;

  const _CellData.blank()
      : date = null,
        text = '',
        blank = true,
        weekend = false,
        selected = false,
        today = false;

  const _CellData({
    required this.date,
    required this.text,
    required this.weekend,
    required this.selected,
    required this.today,
  }) : blank = false;
}

class _DateSheetState extends State<_DateSheet> {
  late bool _lunarMode;
  late DateTime _selected;
  late int _year;
  late int _month;
  late int _lunarYear;
  late int _lunarMonth;
  late int _yearPageStart;
  bool _showYears = false;

  /// 星期从「日」开始，与需求中的顺序一致
  static const List<String> _weekNames = ['日', '一', '二', '三', '四', '五', '六'];
  static const int _yearsPerPage = 12;

  @override
  void initState() {
    super.initState();
    _lunarMode = widget.initialLunarMode;
    _selected = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _year = _selected.year;
    _month = _selected.month;
    final lunar = Solar.fromDate(_selected).getLunar();
    _lunarYear = lunar.getYear();
    _lunarMonth = lunar.getMonth();
    _yearPageStart = (_year ~/ _yearsPerPage) * _yearsPerPage;
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _canPrev() {
    if (_lunarMode) {
      final prev = LunarMonth.fromYm(_lunarYear, _lunarMonth)?.next(-1);
      if (prev == null) return false;
      final s = Lunar.fromYmd(prev.getYear(), prev.getMonth(), 1).getSolar();
      return !DateTime(s.getYear(), s.getMonth(), s.getDay())
          .isBefore(widget.firstDate);
    }
    return !DateTime(_year, _month - 1, 1).isBefore(widget.firstDate);
  }

  bool _canNext() {
    if (_lunarMode) {
      final next = LunarMonth.fromYm(_lunarYear, _lunarMonth)?.next(1);
      if (next == null) return false;
      final s = Lunar.fromYmd(
        next.getYear(),
        next.getMonth(),
        next.getDayCount(),
      ).getSolar();
      return !DateTime(s.getYear(), s.getMonth(), s.getDay())
          .isAfter(widget.lastDate);
    }
    return !DateTime(_year, _month + 1, 1).isAfter(widget.lastDate);
  }

  void _step(int delta) {
    setState(() {
      if (_lunarMode) {
        final m = LunarMonth.fromYm(_lunarYear, _lunarMonth)!.next(delta);
        _lunarYear = m.getYear();
        _lunarMonth = m.getMonth();
      } else {
        var y = _year;
        var m = _month + delta;
        if (m < 1) { m = 12; y--; }
        if (m > 12) { m = 1; y++; }
        _year = y;
        _month = m;
      }
    });
  }

  List<_CellData> _buildCells() {
    final cells = <_CellData>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (!_lunarMode) {
      // 阳历模式：只显示公历日号，不显示任何农历文字
      final lead = DateTime(_year, _month, 1).weekday % 7;
      final days = DateTime(_year, _month + 1, 0).day;
      for (var i = 0; i < lead; i++) {
        cells.add(const _CellData.blank());
      }
      for (var d = 1; d <= days; d++) {
        final date = DateTime(_year, _month, d);
        cells.add(_CellData(
          date: date,
          text: '$d',
          weekend: date.weekday >= 6,
          selected: _sameDay(date, _selected),
          today: _sameDay(date, today),
        ));
      }
    } else {
      // 农历模式：只显示农历日，不显示公历数字
      final firstSolar = Lunar.fromYmd(_lunarYear, _lunarMonth, 1).getSolar();
      final lead = DateTime(
        firstSolar.getYear(),
        firstSolar.getMonth(),
        firstSolar.getDay(),
      ).weekday % 7;
      final days = lunarMonthDays(_lunarYear, _lunarMonth);
      for (var i = 0; i < lead; i++) {
        cells.add(const _CellData.blank());
      }
      for (var d = 1; d <= days; d++) {
        final lunar = Lunar.fromYmd(_lunarYear, _lunarMonth, d);
        final solar = lunar.getSolar();
        final date = DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
        cells.add(_CellData(
          date: date,
          text: lunar.getDayInChinese(),
          weekend: date.weekday >= 6,
          selected: _sameDay(date, _selected),
          today: _sameDay(date, today),
        ));
      }
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Color(0x29000000), blurRadius: 22, offset: Offset(0, -5)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 9),
              Container(
                width: 44, height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2DBD2),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 13),
              _buildTabs(),
              const SizedBox(height: 13),
              _buildSelectedBar(),
              const SizedBox(height: 12),
              _buildNav(),
              if (_showYears) ...[
                const SizedBox(height: 8),
                _buildYearPanel(),
              ] else ...[
                const SizedBox(height: 6),
                _buildWeekHeader(),
                const SizedBox(height: 4),
                _buildGrid(_buildCells()),
              ],
              const SizedBox(height: 12),
              _buildActions(),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.segmentBg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            _buildTab('阳历', false),
            _buildTab('农历', true),
          ],
        ),
      );

  Widget _buildTab(String label, bool lunar) {
    final active = _lunarMode == lunar;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_lunarMode == lunar) return;
          setState(() {
            _lunarMode = lunar;
            _showYears = false;
            final l = Solar.fromDate(_selected).getLunar();
            _lunarYear = l.getYear();
            _lunarMonth = l.getMonth();
            _year = _selected.year;
            _month = _selected.month;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [AppColors.orangeLight, AppColors.orange])
                : null,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x40E8893A),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: active ? AppColors.orangeInk : AppColors.inkSub,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedBar() {
    final lunar = Solar.fromDate(_selected).getLunar();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFDF1E2), Color(0xFFFBE6CC)],
        ),
        borderRadius: BorderRadius.all(Radius.circular(11)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _lunarMode
                      ? '农历${lunar.getMonthInChinese()}月${lunar.getDayInChinese()}'
                      : solarFullText(_selected),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _lunarMode
                      ? '${lunar.getYearInChinese()}年'
                      : '阳历 ${_selected.month}月${_selected.day}日',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lunarInk,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              _lunarMode ? '农历' : '阳历',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNav() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _showYears = !_showYears),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(
                      _lunarMode
                          ? lunarMonthTitle(_lunarYear, _lunarMonth)
                          : '$_year年 $_month月',
                      style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _showYears ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: AppColors.orangeDark,
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 22),
                  color: AppColors.inkSub,
                  onPressed: _canPrev() ? () => _step(-1) : null,
                ),
                const SizedBox(width: 22),
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 22),
                  color: AppColors.inkSub,
                  onPressed: _canNext() ? () => _step(1) : null,
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildYearPanel() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.paper2,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _yearPageStart <= widget.firstDate.year
                      ? null
                      : () => setState(
                          () => _yearPageStart -= _yearsPerPage),
                ),
                const Text('选择年份',
                  style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: AppColors.inkSub)),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _yearPageStart + _yearsPerPage >= widget.lastDate.year
                      ? null
                      : () => setState(
                          () => _yearPageStart += _yearsPerPage),
                ),
              ],
            ),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 2.1,
              children: List.generate(_yearsPerPage, (i) {
                final y = _yearPageStart + i;
                final active = _lunarMode ? y == _lunarYear : y == _year;
                final enabled = y >= widget.firstDate.year &&
                    y <= widget.lastDate.year;
                return InkWell(
                  onTap: enabled
                      ? () => setState(() {
                          final currentDay = _selected.day;
                          if (_lunarMode) {
                            final lunar =
                                Solar.fromDate(_selected).getLunar();
                            _selected = lunarOccurrence(
                              _lunarMonth,
                              lunar.getDay(),
                              y,
                            );
                            final nextLunar =
                                Solar.fromDate(_selected).getLunar();
                            _lunarYear = nextLunar.getYear();
                            _lunarMonth = nextLunar.getMonth();
                          } else {
                            final lastDay = DateTime(y, _month + 1, 0).day;
                            final day = currentDay <= lastDay
                                ? currentDay
                                : lastDay;
                            _year = y;
                            _selected = DateTime(y, _month, day);
                          }
                          _showYears = false;
                        })
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? AppColors.orange : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$y年',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        color: !enabled
                            ? AppColors.mutedOf(context)
                            : active
                                ? Colors.white
                                : AppColors.inkOf(context),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      );

  Widget _buildWeekHeader() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Row(
              children: _weekNames.map((w) => Expanded(
                child: Text(
                  w,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: w == '六' || w == '日'
                        ? AppColors.orangeDark
                        : AppColors.inkMuted,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 6),
            const Divider(height: 1, color: AppColors.divider),
          ],
        ),
      );

  Widget _buildGrid(List<_CellData> cells) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      rows.add(Row(
        children: cells
            .skip(i)
            .take(7)
            .map((c) => Expanded(child: _buildCell(c)))
            .toList(),
      ));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: rows),
    );
  }

  Widget _buildCell(_CellData cell) {
    if (cell.blank) return const SizedBox(height: 46);
    return InkWell(
      onTap: () => setState(() => _selected = cell.date!),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: cell.selected
              ? AppColors.orange
              : (cell.today ? AppColors.lunarBg : Colors.transparent),
          borderRadius: BorderRadius.circular(8),
          boxShadow: cell.selected
              ? const [
                  BoxShadow(
                    color: Color(0x59E8893A),
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              cell.text,
              style: TextStyle(
                fontSize: cell.text.length > 2 ? 11 : 14.5,
                fontWeight:
                    cell.selected ? FontWeight.w800 : FontWeight.w600,
                color: cell.selected
                    ? Colors.white
                    : (cell.weekend ? AppColors.orangeDark : AppColors.ink),
              ),
            ),
            if (cell.today && !cell.selected)
              Positioned(
                bottom: 3,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.orangeDark,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: _buildAction('取消', false, () => Navigator.pop(context)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildAction('确定', true, () {
                Navigator.pop(
                  context,
                  LunarDateResult(date: _selected, isLunar: _lunarMode),
                );
              }),
            ),
          ],
        ),
      );

  Widget _buildAction(String label, bool primary, VoidCallback onTap) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: primary
                  ? const LinearGradient(
                      colors: [Color(0xFFF6B878), AppColors.orangeDark])
                  : null,
              color: primary ? null : AppColors.cancelBg,
              borderRadius: BorderRadius.circular(999),
              boxShadow: primary
                  ? const [
                      BoxShadow(
                        color: Color(0x4DE8893A),
                        blurRadius: 12,
                        offset: Offset(0, 5),
                      )
                    ]
                  : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: primary ? Colors.white : AppColors.inkSub,
              ),
            ),
          ),
        ),
      );
}
