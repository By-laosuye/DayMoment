import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/settings_providers.dart';
import '../../shared/widgets/capsule_button.dart';
import '../../shared/widgets/wood_background.dart';

class ThemePage extends ConsumerStatefulWidget {
  const ThemePage({super.key});

  @override
  ConsumerState<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends ConsumerState<ThemePage> {
  late String _selected;
  late bool _bg, _bold, _round;
  late double _radius, _shadow;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsStoreProvider);
    _selected = s.template;
    _bg = s.bgEnabled; _bold = s.fontBold; _round = s.roundCorner;
    _radius = s.cornerRadius; _shadow = s.shadow;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WoodBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('主题模板',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.paperOf(context),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [BoxShadow(
                          color: Color(0x22000000), blurRadius: 8)]),
                      child: const Icon(Icons.calendar_month, size: 15),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 200,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: kTemplateNames.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final id = kTemplateNames.keys.toList()[i];
                    return _TemplateCard(
                      id: id, name: kTemplateNames[id]!,
                      selected: id == _selected,
                      onTap: () => setState(() => _selected = id),
                    );
                  },
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.infoOf(context),
                    borderRadius: BorderRadius.circular(20)),
                  child: ListView(
                    children: [
                      _switch('背景图片', _bg, (v) => setState(() => _bg = v)),
                      _switch('字体粗细', _bold, (v) => setState(() => _bold = v)),
                      _switch('卡片圆角', _round, (v) => setState(() => _round = v)),
                      Text('圆角大小 ${_radius.round()}',
                        style: const TextStyle(fontSize: 12)),
                      Slider(
                        value: _radius, min: 8, max: 32,
                        onChanged: (v) => setState(() => _radius = v)),
                      Text('柔和阴影 ${(_shadow * 100).round()}%',
                        style: const TextStyle(fontSize: 12)),
                      Slider(
                        value: _shadow, min: 0.02, max: 0.25,
                        onChanged: (v) => setState(() => _shadow = v)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
                child: CapsuleButton(
                  label: '应用主题', expanded: true,
                  onTap: () async {
                    final s = ref.read(settingsStoreProvider);
                    await s.setTemplate(_selected);
                    await s.setBgEnabled(_bg);
                    await s.setFontBold(_bold);
                    await s.setRoundCorner(_round);
                    await s.setCornerRadius(_radius);
                    await s.setShadow(_shadow);
                    ref.invalidate(themeModeProvider);
                    if (context.mounted) context.pop(_selected);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        title: Text(label, style: const TextStyle(fontSize: 13)),
        value: value, onChanged: onChanged,
        contentPadding: EdgeInsets.zero,
      );
}

class _TemplateCard extends StatelessWidget {
  final String id, name;
  final bool selected;
  final VoidCallback onTap;
  const _TemplateCard({
    required this.id, required this.name,
    required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = switch (id) {
      presetClassic => Colors.white,
      presetNote => const Color(0xFFFBF0DA),
      _ => const Color(0xFF252220),
    };
    final txt = id == presetNight ? Colors.white : Colors.black87;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 118, height: 156,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: selected
                  ? Border.all(color: AppColors.orangeDark, width: 2)
                  : null,
              boxShadow: const [BoxShadow(
                color: Color(0x24785832), blurRadius: 14, offset: Offset(0, 6))],
            ),
            child: Column(
              children: [
                if (id == presetClassic)
                  const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Ring(), _Ring()]),
                const SizedBox(height: 8),
                Text(name, style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w800, color: txt)),
                const Spacer(),
                const Text('100', style: TextStyle(
                  fontFamily: 'NotoSansSC', fontSize: 44,
                  fontWeight: FontWeight.w900, color: AppColors.orange)),
                const Spacer(),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 5),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.paperOf(context).withOpacity(0.75),
              borderRadius: BorderRadius.circular(999)),
            child: Text(switch (id) {
              presetClassic => '木纹',
              presetNote => '胶片',
              _ => '暗夜',
            }, style: const TextStyle(fontSize: 10, color: Colors.black54)),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring();
  @override
  Widget build(BuildContext context) => Container(
    width: 8, height: 16,
    margin: const EdgeInsets.only(top: 4, left: 12, right: 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(4),
      color: Colors.grey.shade300),
  );
}
