import 'package:intl/intl.dart';

class Reminder {
  final int? id;
  final int? userId;
  final int? recordId;
  final int? categoryId;
  final String title;
  final String? description;
  final DateTime startTime;
  final ReminderRepeatInterval repeatInterval;
  final int repeatValue;
  final bool isActive;
  final DateTime? lastTriggered;
  final DateTime createdAt;

  Reminder({
    this.id,
    this.userId,
    this.recordId,
    this.categoryId,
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
    int? userId,
    int? recordId,
    int? categoryId,
    String? title,
    String? description,
    DateTime? startTime,
    ReminderRepeatInterval? repeatInterval,
    int? repeatValue,
    bool? isActive,
    DateTime? lastTriggered,
    DateTime? createdAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recordId: recordId ?? this.recordId,
      categoryId: categoryId ?? this.categoryId,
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
      'userId': userId,
      'recordId': recordId,
      'categoryId': categoryId,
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
      userId: map['userId'],
      recordId: map['recordId'],
      categoryId: map['categoryId'],
      title: map['title'],
      description: map['description'],
      startTime: DateTime.parse(map['startTime']),
      repeatInterval: ReminderRepeatInterval.values[map['repeatInterval']],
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
      case ReminderRepeatInterval.minutes:
        return '每${repeatValue}分钟';
      case ReminderRepeatInterval.hours:
        return '每${repeatValue}小时';
      case ReminderRepeatInterval.days:
        return '每${repeatValue}天';
      case ReminderRepeatInterval.weeks:
        return '每${repeatValue}周';
      case ReminderRepeatInterval.months:
        return '每${repeatValue}月';
      case ReminderRepeatInterval.years:
        return '每${repeatValue}年';
    }
  }

  Duration get repeatDuration {
    switch (repeatInterval) {
      case ReminderRepeatInterval.minutes:
        return Duration(minutes: repeatValue);
      case ReminderRepeatInterval.hours:
        return Duration(hours: repeatValue);
      case ReminderRepeatInterval.days:
        return Duration(days: repeatValue);
      case ReminderRepeatInterval.weeks:
        return Duration(days: repeatValue * 7);
      case ReminderRepeatInterval.months:
        return Duration(days: repeatValue * 30);
      case ReminderRepeatInterval.years:
        return Duration(days: repeatValue * 365);
    }
  }

  bool get isIndependentReminder {
    return recordId == null;
  }
}

enum ReminderRepeatInterval {
  minutes,
  hours,
  days,
  weeks,
  months,
  years,
}

extension ReminderRepeatIntervalExtension on ReminderRepeatInterval {
  String get displayName {
    switch (this) {
      case ReminderRepeatInterval.minutes:
        return '分钟';
      case ReminderRepeatInterval.hours:
        return '小时';
      case ReminderRepeatInterval.days:
        return '天';
      case ReminderRepeatInterval.weeks:
        return '周';
      case ReminderRepeatInterval.months:
        return '月';
      case ReminderRepeatInterval.years:
        return '年';
    }
  }
}
