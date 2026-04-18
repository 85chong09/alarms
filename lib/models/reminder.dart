import 'package:intl/intl.dart';

class Reminder {
  final int? id;
  final int? recordId;
  final String title;
  final String? description;
  final DateTime startTime;
  final RepeatInterval repeatInterval;
  final int repeatValue;
  final bool isActive;
  final DateTime? lastTriggered;
  final DateTime createdAt;

  Reminder({
    this.id,
    this.recordId,
    required this.title,
    this.description,
    required this.startTime,
    required this.repeatInterval,
    required this.repeatValue,
    this.isActive = true,
    this.lastTriggered,
    required this.createdAt,
  });

  Reminder copyWith({
    int? id,
    int? recordId,
    String? title,
    String? description,
    DateTime? startTime,
    RepeatInterval? repeatInterval,
    int? repeatValue,
    bool? isActive,
    DateTime? lastTriggered,
    DateTime? createdAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      recordId: recordId ?? this.recordId,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      repeatInterval: repeatInterval ?? this.repeatInterval,
      repeatValue: repeatValue ?? this.repeatValue,
      isActive: isActive ?? this.isActive,
      lastTriggered: lastTriggered ?? this.lastTriggered,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recordId': recordId,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'repeatInterval': repeatInterval.index,
      'repeatValue': repeatValue,
      'isActive': isActive ? 1 : 0,
      'lastTriggered': lastTriggered?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Reminder fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'],
      recordId: map['recordId'],
      title: map['title'],
      description: map['description'],
      startTime: DateTime.parse(map['startTime']),
      repeatInterval: RepeatInterval.values[map['repeatInterval']],
      repeatValue: map['repeatValue'],
      isActive: map['isActive'] == 1,
      lastTriggered: map['lastTriggered'] != null ? DateTime.parse(map['lastTriggered']) : null,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  String get formattedStartTime {
    return DateFormat('yyyy-MM-dd HH:mm').format(startTime);
  }

  String get repeatText {
    switch (repeatInterval) {
      case RepeatInterval.minutes:
        return '每${repeatValue}分钟';
      case RepeatInterval.hours:
        return '每${repeatValue}小时';
      case RepeatInterval.days:
        return '每${repeatValue}天';
      case RepeatInterval.weeks:
        return '每${repeatValue}周';
      case RepeatInterval.months:
        return '每${repeatValue}月';
      case RepeatInterval.years:
        return '每${repeatValue}年';
    }
  }

  Duration get repeatDuration {
    switch (repeatInterval) {
      case RepeatInterval.minutes:
        return Duration(minutes: repeatValue);
      case RepeatInterval.hours:
        return Duration(hours: repeatValue);
      case RepeatInterval.days:
        return Duration(days: repeatValue);
      case RepeatInterval.weeks:
        return Duration(days: repeatValue * 7);
      case RepeatInterval.months:
        return Duration(days: repeatValue * 30);
      case RepeatInterval.years:
        return Duration(days: repeatValue * 365);
    }
  }
}

enum RepeatInterval {
  minutes,
  hours,
  days,
  weeks,
  months,
  years,
}

extension RepeatIntervalExtension on RepeatInterval {
  String get displayName {
    switch (this) {
      case RepeatInterval.minutes:
        return '分钟';
      case RepeatInterval.hours:
        return '小时';
      case RepeatInterval.days:
        return '天';
      case RepeatInterval.weeks:
        return '周';
      case RepeatInterval.months:
        return '月';
      case RepeatInterval.years:
        return '年';
    }
  }
}
