import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/day_event.dart';
import '../../providers/event_providers.dart';
import '../../providers/settings_providers.dart';
import '../../shared/widgets/day_card.dart';
import '../../shared/widgets/wood_background.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(eventsProvider);
    final cardView = ref.watch(homeCardViewProvider);
    return Scaffold(
      floatingActionButton: _AddPill(onTap: () => context.push('/add')),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: WoodBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              // 两行式头部：品牌 + 副标题 + 设置按钮
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: const TextSpan(
                            text: 'DayMoment',
                            style: TextStyle(
                              fontSize: 25, fontWeight: FontWeight.w800,
                              fontVariations: [FontVariation('wght', 800)],
                              color: AppColors.ink),
                            children: [
                              TextSpan(text: '.',
                                  style: TextStyle(color: AppColors.orange)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text('记录每一个值得记住的日子',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.mutedOf(context))),
                      ],
                    ),
                  ),
                  _HeaderIcon(Icons.settings_outlined,
                      () => context.push('/settings')),
                ]),
              ),
              const SizedBox(height: 18),
              _ViewSwitch(
                cardView: cardView,
                onChanged: (v) => ref.read(homeCardViewProvider.notifier).toggle(v),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: async.when(
                  loading: () => const Center(
                      child: CircularProgressIndicator(color: AppColors.orange)),
                  error: (e, _) => Center(child: Text('读取失败: $e')),
                  data: (events) {
                    final sorted = sortEvents(events);
                    if (sorted.isEmpty) return const _EmptyView();
                    return _HomePager(
                      cardView: cardView,
                      onViewChanged: (v) =>
                          ref.read(homeCardViewProvider.notifier).toggle(v),
                      cardPage: _buildList(context, ref, sorted, cardMode: true),
                      listPage: _buildList(context, ref, sorted, cardMode: false),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    List<DayEvent> sorted, {
    required bool cardMode,
  }) {
    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: () async => ref.invalidate(eventsProvider),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 6, bottom: 100),
        itemCount: sorted.length,
        itemBuilder: (_, i) => DayCard(
          event: sorted[i],
          listMode: !cardMode,
          primary: sorted[i].pinned || i == 0,
          onTap: () => context.push('/detail/${sorted[i].id}'),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderIcon(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 46, height: 46,
            alignment: Alignment.center,
            child: Icon(icon, size: 25, color: AppColors.ink),
          ),
        ),
      );
}

class _ViewSwitch extends StatelessWidget {
  final bool cardView;
  final ValueChanged<bool> onChanged;
  const _ViewSwitch({required this.cardView, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(AppShadows.pill),
          boxShadow: AppShadows.small,
        ),
        child: Row(children: [
          _tab(true, Icons.grid_view_rounded, '大图卡片'),
          _tab(false, Icons.format_list_bulleted_rounded, '简洁列表'),
        ]),
      );

  Widget _tab(bool isCard, IconData icon, String label) {
    final on = cardView == isCard;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(isCard),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: on
              ? BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.cream, AppColors.orange]),
                  borderRadius: BorderRadius.circular(AppShadows.pill),
                  boxShadow: AppShadows.fab,
                )
              : null,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 15, color: on ? Colors.white : AppColors.inkMuted),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: on ? Colors.white : AppColors.inkMuted)),
          ]),
        ),
      ),
    );
  }
}

class _AddPill extends StatelessWidget {
  final VoidCallback onTap;
  const _AddPill({required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppShadows.pill),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppColors.cream, AppColors.orange]),
              borderRadius: BorderRadius.circular(AppShadows.pill),
              boxShadow: AppShadows.fab,
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.add_rounded, size: 20, color: Colors.white),
              SizedBox(width: 8),
              Text('记录新日子',
                  style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: Colors.white)),
            ]),
          ),
        ),
      );
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.auto_stories_rounded, size: 72, color: AppColors.apricot),
          const SizedBox(height: 12),
          Text('还没有记录的日子',
              style: TextStyle(fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.subOf(context))),
          const SizedBox(height: 4),
          Text('点下方按钮，记下第一个重要日子',
              style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context))),
        ]),
      );
}

/// 首页两个 tab 的滑动容器：
/// 手指拖动时页面实时跟随，松手后惯性吸附到目标页；
/// 与顶部 tab 点击通过 cardView 状态双向同步。
class _HomePager extends StatefulWidget {
  final bool cardView;
  final ValueChanged<bool> onViewChanged;
  final Widget cardPage;
  final Widget listPage;

  const _HomePager({
    required this.cardView,
    required this.onViewChanged,
    required this.cardPage,
    required this.listPage,
  });

  @override
  State<_HomePager> createState() => _HomePagerState();
}

class _HomePagerState extends State<_HomePager> {
  late final PageController _controller;
  bool _syncingFromSwipe = false;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.cardView ? 0 : 1);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(bool cardView) {
    if (!_controller.hasClients) return;
    final page = cardView ? 0 : 1;
    if (_controller.page?.round() == page) return;
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant _HomePager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cardView == widget.cardView) return;
    if (_syncingFromSwipe) {
      // 滑动本身已带动 PageView，交给它的惯性动画完成，不重复打断
      _syncingFromSwipe = false;
      return;
    }
    // 顶部 tab 点击引起的变化：平滑翻页
    _animateTo(widget.cardView);
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _controller,
      onPageChanged: (page) {
        final cardView = page == 0;
        if (cardView == widget.cardView) return;
        _syncingFromSwipe = true;
        widget.onViewChanged(cardView);
      },
      children: [widget.cardPage, widget.listPage],
    );
  }
}
