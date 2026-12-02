import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:daymoment/data/models/day_event.dart';
import 'package:daymoment/data/repositories/event_repository.dart';
import 'package:daymoment/core/utils/date_utils.dart';

/// main.dart 中 overrideWithValue 注入已打开的 Isar
final isarProvider = Provider<Isar>(
  (ref) => throw UnimplementedError('Isar not injected'),
);

final repositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(ref.watch(isarProvider)),
);

final eventsProvider = StreamProvider<List<DayEvent>>(
  (ref) => ref.watch(repositoryProvider).watchAll(),
);

final sortedEventsProvider = Provider<List<DayEvent>>((ref) {
  final events = ref.watch(eventsProvider).valueOrNull ?? [];
  return sortEvents(events);
});

final eventByIdProvider = Provider.family<DayEvent?, int>((ref, id) {
  final events = ref.watch(eventsProvider).valueOrNull ?? [];
  for (final e in events) {
    if (e.id == id) return e;
  }
  return null;
});
