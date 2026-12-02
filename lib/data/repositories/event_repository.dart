import 'package:isar/isar.dart';
import 'package:daymoment/data/models/day_event.dart';

class EventRepository {
  final Isar _isar;
  EventRepository(this._isar);

  /// 只负责取数与落盘；排序统一交给 sortEvents 在内存完成，
  /// 避免依赖 Isar 生成方法名（版本间不稳定）。
  ///
  /// Isar 的 where().watch() 在冷启动时不会主动发射当前结果（空库尤其明显），
  /// 会导致 UI 永远停在 loading。这里先同步发一次当前数据，再接 watch。
  Stream<List<DayEvent>> watchAll() async* {
    yield await getAll();
    yield* _isar.dayEvents.where().watch();
  }

  Future<List<DayEvent>> getAll() => _isar.dayEvents.where().findAll();

  /// 保存事件。若该事件标记 showInWidget，则先清除其他事件的展示标记，
  /// 保证桌面小组件全局最多只展示一个。
  Future<int> save(DayEvent event) => _isar.writeTxn(() async {
        if (event.showInWidget) {
          final all = await _isar.dayEvents.where().findAll();
          for (final e in all) {
            if (e.id != event.id && e.showInWidget) {
              e.showInWidget = false;
              await _isar.dayEvents.put(e);
            }
          }
        }
        return _isar.dayEvents.put(event);
      });

  Future<bool> delete(int id) =>
      _isar.writeTxn(() => _isar.dayEvents.delete(id));

  Future<void> pin(int id, bool value) => _isar.writeTxn(() async {
        final e = await _isar.dayEvents.get(id);
        if (e != null) {
          e.pinned = value;
          await _isar.dayEvents.put(e);
        }
      });
}
