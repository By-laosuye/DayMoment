// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_event.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetDayEventCollection on Isar {
  IsarCollection<DayEvent> get dayEvents => this.collection();
}

const DayEventSchema = CollectionSchema(
  name: r'DayEvent',
  id: 3111362092862764105,
  properties: {
    r'bgImagePath': PropertySchema(
      id: 0,
      name: r'bgImagePath',
      type: IsarType.string,
    ),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.long,
    ),
    r'isBirthday': PropertySchema(
      id: 2,
      name: r'isBirthday',
      type: IsarType.bool,
    ),
    r'isLunar': PropertySchema(
      id: 3,
      name: r'isLunar',
      type: IsarType.bool,
    ),
    r'milestoneJson': PropertySchema(
      id: 4,
      name: r'milestoneJson',
      type: IsarType.string,
    ),
    r'note': PropertySchema(
      id: 5,
      name: r'note',
      type: IsarType.string,
    ),
    r'pinned': PropertySchema(
      id: 6,
      name: r'pinned',
      type: IsarType.bool,
    ),
    r'repeat': PropertySchema(
      id: 7,
      name: r'repeat',
      type: IsarType.byte,
      enumMap: _DayEventrepeatEnumValueMap,
    ),
    r'showInWidget': PropertySchema(
      id: 8,
      name: r'showInWidget',
      type: IsarType.bool,
    ),
    r'targetDate': PropertySchema(
      id: 9,
      name: r'targetDate',
      type: IsarType.dateTime,
    ),
    r'templateId': PropertySchema(
      id: 10,
      name: r'templateId',
      type: IsarType.string,
    ),
    r'title': PropertySchema(
      id: 11,
      name: r'title',
      type: IsarType.string,
    ),
    r'type': PropertySchema(
      id: 12,
      name: r'type',
      type: IsarType.byte,
      enumMap: _DayEventtypeEnumValueMap,
    )
  },
  estimateSize: _dayEventEstimateSize,
  serialize: _dayEventSerialize,
  deserialize: _dayEventDeserialize,
  deserializeProp: _dayEventDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _dayEventGetId,
  getLinks: _dayEventGetLinks,
  attach: _dayEventAttach,
  version: '3.1.0+1',
);

int _dayEventEstimateSize(
  DayEvent object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.bgImagePath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.milestoneJson.length * 3;
  {
    final value = object.note;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.templateId.length * 3;
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _dayEventSerialize(
  DayEvent object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.bgImagePath);
  writer.writeLong(offsets[1], object.createdAt);
  writer.writeBool(offsets[2], object.isBirthday);
  writer.writeBool(offsets[3], object.isLunar);
  writer.writeString(offsets[4], object.milestoneJson);
  writer.writeString(offsets[5], object.note);
  writer.writeBool(offsets[6], object.pinned);
  writer.writeByte(offsets[7], object.repeat.index);
  writer.writeBool(offsets[8], object.showInWidget);
  writer.writeDateTime(offsets[9], object.targetDate);
  writer.writeString(offsets[10], object.templateId);
  writer.writeString(offsets[11], object.title);
  writer.writeByte(offsets[12], object.type.index);
}

DayEvent _dayEventDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DayEvent();
  object.bgImagePath = reader.readStringOrNull(offsets[0]);
  object.createdAt = reader.readLong(offsets[1]);
  object.id = id;
  object.isBirthday = reader.readBool(offsets[2]);
  object.isLunar = reader.readBool(offsets[3]);
  object.milestoneJson = reader.readString(offsets[4]);
  object.note = reader.readStringOrNull(offsets[5]);
  object.pinned = reader.readBool(offsets[6]);
  object.repeat =
      _DayEventrepeatValueEnumMap[reader.readByteOrNull(offsets[7])] ??
          RepeatMode.yearly;
  object.showInWidget = reader.readBool(offsets[8]);
  object.targetDate = reader.readDateTime(offsets[9]);
  object.templateId = reader.readString(offsets[10]);
  object.title = reader.readString(offsets[11]);
  object.type = _DayEventtypeValueEnumMap[reader.readByteOrNull(offsets[12])] ??
      EventType.countUp;
  return object;
}

P _dayEventDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readBool(offset)) as P;
    case 7:
      return (_DayEventrepeatValueEnumMap[reader.readByteOrNull(offset)] ??
          RepeatMode.yearly) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readDateTime(offset)) as P;
    case 10:
      return (reader.readString(offset)) as P;
    case 11:
      return (reader.readString(offset)) as P;
    case 12:
      return (_DayEventtypeValueEnumMap[reader.readByteOrNull(offset)] ??
          EventType.countUp) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _DayEventrepeatEnumValueMap = {
  'yearly': 0,
  'monthly': 1,
  'once': 2,
  'none': 3,
};
const _DayEventrepeatValueEnumMap = {
  0: RepeatMode.yearly,
  1: RepeatMode.monthly,
  2: RepeatMode.once,
  3: RepeatMode.none,
};
const _DayEventtypeEnumValueMap = {
  'countUp': 0,
  'countdown': 1,
};
const _DayEventtypeValueEnumMap = {
  0: EventType.countUp,
  1: EventType.countdown,
};

Id _dayEventGetId(DayEvent object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _dayEventGetLinks(DayEvent object) {
  return [];
}

void _dayEventAttach(IsarCollection<dynamic> col, Id id, DayEvent object) {
  object.id = id;
}

extension DayEventQueryWhereSort on QueryBuilder<DayEvent, DayEvent, QWhere> {
  QueryBuilder<DayEvent, DayEvent, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension DayEventQueryWhere on QueryBuilder<DayEvent, DayEvent, QWhereClause> {
  QueryBuilder<DayEvent, DayEvent, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension DayEventQueryFilter
    on QueryBuilder<DayEvent, DayEvent, QFilterCondition> {
  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'bgImagePath',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      bgImagePathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'bgImagePath',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bgImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      bgImagePathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'bgImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'bgImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'bgImagePath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'bgImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'bgImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'bgImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'bgImagePath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> bgImagePathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bgImagePath',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      bgImagePathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'bgImagePath',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> createdAtEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> createdAtGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> createdAtLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> createdAtBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> isBirthdayEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isBirthday',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> isLunarEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isLunar',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> milestoneJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestoneJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      milestoneJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'milestoneJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> milestoneJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'milestoneJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> milestoneJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'milestoneJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      milestoneJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'milestoneJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> milestoneJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'milestoneJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> milestoneJsonContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'milestoneJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> milestoneJsonMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'milestoneJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      milestoneJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestoneJson',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      milestoneJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'milestoneJson',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'note',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'note',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'note',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'note',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'note',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> noteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'note',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> pinnedEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pinned',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> repeatEqualTo(
      RepeatMode value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'repeat',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> repeatGreaterThan(
    RepeatMode value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'repeat',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> repeatLessThan(
    RepeatMode value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'repeat',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> repeatBetween(
    RepeatMode lower,
    RepeatMode upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'repeat',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> showInWidgetEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showInWidget',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> targetDateEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetDate',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> targetDateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'targetDate',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> targetDateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'targetDate',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> targetDateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'targetDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'templateId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'templateId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'templateId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'templateId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'templateId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'templateId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'templateId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'templateId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> templateIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'templateId',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition>
      templateIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'templateId',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'title',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> typeEqualTo(
      EventType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'type',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> typeGreaterThan(
    EventType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'type',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> typeLessThan(
    EventType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'type',
        value: value,
      ));
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterFilterCondition> typeBetween(
    EventType lower,
    EventType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'type',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension DayEventQueryObject
    on QueryBuilder<DayEvent, DayEvent, QFilterCondition> {}

extension DayEventQueryLinks
    on QueryBuilder<DayEvent, DayEvent, QFilterCondition> {}

extension DayEventQuerySortBy on QueryBuilder<DayEvent, DayEvent, QSortBy> {
  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByBgImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgImagePath', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByBgImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgImagePath', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByIsBirthday() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBirthday', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByIsBirthdayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBirthday', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByIsLunar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isLunar', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByIsLunarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isLunar', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByMilestoneJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneJson', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByMilestoneJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneJson', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByPinned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pinned', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByPinnedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pinned', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByRepeat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeat', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByRepeatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeat', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByShowInWidget() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showInWidget', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByShowInWidgetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showInWidget', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByTargetDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDate', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByTargetDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDate', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByTemplateId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'templateId', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByTemplateIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'templateId', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> sortByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension DayEventQuerySortThenBy
    on QueryBuilder<DayEvent, DayEvent, QSortThenBy> {
  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByBgImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgImagePath', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByBgImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bgImagePath', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByIsBirthday() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBirthday', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByIsBirthdayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBirthday', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByIsLunar() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isLunar', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByIsLunarDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isLunar', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByMilestoneJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneJson', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByMilestoneJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'milestoneJson', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByPinned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pinned', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByPinnedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pinned', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByRepeat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeat', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByRepeatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'repeat', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByShowInWidget() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showInWidget', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByShowInWidgetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showInWidget', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByTargetDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDate', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByTargetDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDate', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByTemplateId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'templateId', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByTemplateIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'templateId', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QAfterSortBy> thenByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension DayEventQueryWhereDistinct
    on QueryBuilder<DayEvent, DayEvent, QDistinct> {
  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByBgImagePath(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bgImagePath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByIsBirthday() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isBirthday');
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByIsLunar() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isLunar');
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByMilestoneJson(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'milestoneJson',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByNote(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'note', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByPinned() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pinned');
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByRepeat() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'repeat');
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByShowInWidget() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showInWidget');
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByTargetDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetDate');
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByTemplateId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'templateId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByTitle(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DayEvent, DayEvent, QDistinct> distinctByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'type');
    });
  }
}

extension DayEventQueryProperty
    on QueryBuilder<DayEvent, DayEvent, QQueryProperty> {
  QueryBuilder<DayEvent, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<DayEvent, String?, QQueryOperations> bgImagePathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bgImagePath');
    });
  }

  QueryBuilder<DayEvent, int, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<DayEvent, bool, QQueryOperations> isBirthdayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isBirthday');
    });
  }

  QueryBuilder<DayEvent, bool, QQueryOperations> isLunarProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isLunar');
    });
  }

  QueryBuilder<DayEvent, String, QQueryOperations> milestoneJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'milestoneJson');
    });
  }

  QueryBuilder<DayEvent, String?, QQueryOperations> noteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'note');
    });
  }

  QueryBuilder<DayEvent, bool, QQueryOperations> pinnedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pinned');
    });
  }

  QueryBuilder<DayEvent, RepeatMode, QQueryOperations> repeatProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'repeat');
    });
  }

  QueryBuilder<DayEvent, bool, QQueryOperations> showInWidgetProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showInWidget');
    });
  }

  QueryBuilder<DayEvent, DateTime, QQueryOperations> targetDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetDate');
    });
  }

  QueryBuilder<DayEvent, String, QQueryOperations> templateIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'templateId');
    });
  }

  QueryBuilder<DayEvent, String, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }

  QueryBuilder<DayEvent, EventType, QQueryOperations> typeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'type');
    });
  }
}
