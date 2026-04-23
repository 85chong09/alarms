import 'dart:io';

import 'package:flutter/foundation.dart' hide Category;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../models/category.dart';
import '../models/entry.dart';
import '../models/reminder.dart';
import '../models/user.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/platform_utils.dart' as platform;

class ReminderProvider with ChangeNotifier {
  final StorageService _storageService;
  final NotificationService _notificationService = NotificationService();
  final ImagePicker _imagePicker = ImagePicker();

  User? _currentUser;
  List<Category> _categories = [];
  List<Entry> _entries = [];
  List<Reminder> _reminders = [];
  bool _isInitialized = false;
  String? _initializationError;

  List<Category> get categories => List.unmodifiable(_categories);
  List<Entry> get entries => List.unmodifiable(_entries);
  List<Reminder> get reminders => List.unmodifiable(_reminders);
  bool get isInitialized => _isInitialized;
  String? get initializationError => _initializationError;
  bool get isWeb => platform.isWeb;
  bool get supportsNotifications => !platform.isWeb;
  User? get currentUser => _currentUser;
  int? get currentUserId => _currentUser?.id;

  ReminderProvider({required StorageService storageService})
      : _storageService = storageService {
    _initialize();
  }

  void setCurrentUser(User? user) {
    _currentUser = user;
    _loadAllData();
  }

  Future<void> _initialize() async {
    try {
      await _storageService.init();
      _isInitialized = true;
      _initializationError = null;
    } catch (e) {
      _initializationError = e.toString();
      debugPrint('初始化失败: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadCategories(),
      _loadEntries(),
      _loadReminders(),
    ]);
  }

  Future<void> _loadCategories() async {
    if (_currentUser != null) {
      _categories = await _storageService.getCategoriesByUser(_currentUser!.id);
    } else {
      _categories = await _storageService.getCategories();
    }
    notifyListeners();
  }

  Future<void> _loadEntries() async {
    if (_currentUser != null) {
      _entries = await _storageService.getRecordsByUser(_currentUser!.id);
    } else {
      _entries = await _storageService.getRecords();
    }
    notifyListeners();
  }

  Future<void> _loadReminders() async {
    if (_currentUser != null) {
      _reminders = await _storageService.getRemindersByUser(_currentUser!.id);
    } else {
      _reminders = await _storageService.getReminders();
    }
    notifyListeners();
  }

  Future<void> ensureDefaultCategories() async {
    if (_currentUser == null) return;
    if (_categories.isNotEmpty) return;

    final defaultCategories = [
      Category(
        userId: _currentUser!.id,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      ),
      Category(
        userId: _currentUser!.id,
        name: '花卉',
        type: CategoryType.plant,
        icon: '🌸',
        colorValue: 0xFFE91E63,
      ),
      Category(
        userId: _currentUser!.id,
        name: '宠物',
        type: CategoryType.animal,
        icon: '🐕',
        colorValue: 0xFFFF9800,
      ),
      Category(
        userId: _currentUser!.id,
        name: '家人',
        type: CategoryType.person,
        icon: '👨‍👩‍👧',
        colorValue: 0xFF2196F3,
      ),
      Category(
        userId: _currentUser!.id,
        name: '自己',
        type: CategoryType.person,
        icon: '🧑',
        colorValue: 0xFF9C27B0,
      ),
    ];

    for (var category in defaultCategories) {
      await addCategory(category);
    }
  }

  Future<void> ensureMockData() async {
    if (_currentUser == null) return;
    if (_entries.isNotEmpty) return;
    if (_reminders.isNotEmpty) return;

    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final nextWeek = now.add(const Duration(days: 7));

    final plantCategory = _categories.firstWhere((c) => c.name == '绿植', orElse: () => _categories.firstWhere((c) => c.type == CategoryType.plant, orElse: () => _categories.first));
    final flowerCategory = _categories.firstWhere((c) => c.name == '花卉', orElse: () => _categories.firstWhere((c) => c.type == CategoryType.plant, orElse: () => _categories.first));
    final petCategory = _categories.firstWhere((c) => c.name == '宠物', orElse: () => _categories.firstWhere((c) => c.type == CategoryType.animal, orElse: () => _categories.first));
    final familyCategory = _categories.firstWhere((c) => c.name == '家人', orElse: () => _categories.firstWhere((c) => c.type == CategoryType.person, orElse: () => _categories.first));

    final plantRecord = Entry(
      userId: _currentUser!.id,
      categoryId: plantCategory.id!,
      title: '绿萝浇水',
      description: '每周浇一次水，保持土壤湿润',
      createdAt: now.subtract(const Duration(days: 5)),
    );
    await addRecord(plantRecord);
    final plantRecordId = _entries.last.id!;

    final flowerRecord = Entry(
      userId: _currentUser!.id,
      categoryId: flowerCategory.id!,
      title: '月季花施肥',
      description: '每月施肥一次，使用复合肥',
      createdAt: now.subtract(const Duration(days: 10)),
    );
    await addRecord(flowerRecord);
    final flowerRecordId = _entries.last.id!;

    final petRecord = Entry(
      userId: _currentUser!.id,
      categoryId: petCategory.id!,
      title: '狗狗疫苗',
      description: '每年接种狂犬疫苗和四联疫苗',
      createdAt: now.subtract(const Duration(days: 30)),
    );
    await addRecord(petRecord);
    final petRecordId = _entries.last.id!;

    final familyRecord = Entry(
      userId: _currentUser!.id,
      categoryId: familyCategory.id!,
      title: '妈妈生日',
      description: '记得准备生日礼物和蛋糕',
      createdAt: now.subtract(const Duration(days: 60)),
    );
    await addRecord(familyRecord);
    final familyRecordId = _entries.last.id!;

    await addReminder(Reminder(
      userId: _currentUser!.id,
      recordId: plantRecordId,
      title: '浇水提醒',
      description: '给绿萝浇水',
      startTime: tomorrow,
      repeatInterval: ReminderRepeatInterval.weeks,
      repeatValue: 1,
      isActive: true,
      createdAt: now,
    ));

    await addReminder(Reminder(
      userId: _currentUser!.id,
      recordId: flowerRecordId,
      title: '施肥提醒',
      description: '给月季花施肥',
      startTime: nextWeek,
      repeatInterval: ReminderRepeatInterval.months,
      repeatValue: 1,
      isActive: true,
      createdAt: now,
    ));

    await addReminder(Reminder(
      userId: _currentUser!.id,
      recordId: petRecordId,
      title: '疫苗提醒',
      description: '带狗狗去宠物医院接种疫苗',
      startTime: now.add(const Duration(days: 365)),
      repeatInterval: ReminderRepeatInterval.years,
      repeatValue: 1,
      isActive: true,
      createdAt: now,
    ));

    await addReminder(Reminder(
      userId: _currentUser!.id,
      recordId: familyRecordId,
      title: '生日提醒',
      description: '妈妈的生日',
      startTime: DateTime(now.year + 1, 5, 15, 9, 0),
      repeatInterval: ReminderRepeatInterval.years,
      repeatValue: 1,
      isActive: true,
      createdAt: now,
    ));

    await addReminder(Reminder(
      userId: _currentUser!.id,
      title: '会议提醒',
      description: '每周一上午10点开周会',
      startTime: DateTime(now.year, now.month, now.day, 10, 0).add(const Duration(days: 1)),
      repeatInterval: ReminderRepeatInterval.weeks,
      repeatValue: 1,
      isActive: true,
      createdAt: now,
    ));

    await addReminder(Reminder(
      userId: _currentUser!.id,
      title: '吃药提醒',
      description: '每天早上8点吃药',
      startTime: DateTime(now.year, now.month, now.day, 8, 0).add(const Duration(days: 1)),
      repeatInterval: ReminderRepeatInterval.days,
      repeatValue: 1,
      isActive: false,
      createdAt: now,
    ));
  }

  Future<String?> pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      if (platform.isWeb) {
        return pickedFile.path;
      }

      return _saveImageToAppDirectory(pickedFile);
    } catch (e) {
      debugPrint('选择图片失败: $e');
      return null;
    }
  }

  Future<String?> takePhoto() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      if (platform.isWeb) {
        return pickedFile.path;
      }

      return _saveImageToAppDirectory(pickedFile);
    } catch (e) {
      debugPrint('拍照失败: $e');
      return null;
    }
  }

  Future<String> _saveImageToAppDirectory(XFile pickedFile) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String imagesDir = '${appDir.path}/images';
    
    await Directory(imagesDir).create(recursive: true);
    
    final String fileName = '${const Uuid().v4()}${extension(pickedFile.path)}';
    final String newPath = '$imagesDir/$fileName';
    
    final File originalFile = File(pickedFile.path);
    await originalFile.copy(newPath);
    
    return newPath;
  }

  Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || platform.isWeb) return;
    
    try {
      final File file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('删除图片失败: $e');
    }
  }

  Future<void> addCategory(Category category) async {
    final categoryWithUser = category.copyWith(userId: currentUserId);
    await _storageService.insertCategory(categoryWithUser);
    await _loadCategories();
  }

  Future<void> updateCategory(Category category) async {
    await _storageService.updateCategory(category);
    await _loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _storageService.deleteCategory(id);
    await _loadCategories();
    await _loadEntries();
  }

  Future<void> addRecord(Entry entry) async {
    final entryWithUser = entry.copyWith(userId: currentUserId);
    await _storageService.insertRecord(entryWithUser);
    await _loadEntries();
  }

  Future<void> updateRecord(Entry entry) async {
    await _storageService.updateRecord(entry);
    await _loadEntries();
  }

  Future<void> deleteRecord(int id) async {
    final entry = await _storageService.getRecordById(id);
    if (entry != null && entry.imagePath != null) {
      await deleteImage(entry.imagePath);
    }
    
    await _storageService.deleteRecord(id);
    await _loadEntries();
    await _loadReminders();
  }

  Future<void> addReminder(Reminder reminder) async {
    final reminderWithUser = reminder.copyWith(userId: currentUserId);
    final id = await _storageService.insertReminder(reminderWithUser);
    await _loadReminders();
    
    if (reminder.isActive && supportsNotifications) {
      try {
        final reminderWithId = reminderWithUser.copyWith(id: id);
        await _notificationService.scheduleNotification(reminderWithId);
      } catch (e) {
        debugPrint('调度通知失败: $e');
      }
    }
  }

  Future<void> updateReminder(Reminder reminder) async {
    await _storageService.updateReminder(reminder);
    await _loadReminders();
    
    if (supportsNotifications) {
      try {
        await _notificationService.rescheduleNotification(reminder);
      } catch (e) {
        debugPrint('重新调度通知失败: $e');
      }
    }
  }

  Future<void> deleteReminder(int id) async {
    if (supportsNotifications) {
      try {
        await _notificationService.cancelNotification(id);
      } catch (e) {
        debugPrint('取消通知失败: $e');
      }
    }
    
    await _storageService.deleteReminder(id);
    await _loadReminders();
  }

  Future<void> toggleReminderActive(Reminder reminder) async {
    final updatedReminder = reminder.copyWith(isActive: !reminder.isActive);
    await updateReminder(updatedReminder);
  }

  Future<void> updateReminderLastTriggered(int reminderId) async {
    final reminder = getReminderById(reminderId);
    if (reminder == null) return;

    final updatedReminder = reminder.copyWith(lastTriggered: DateTime.now());
    await _storageService.updateReminder(updatedReminder);
    await _loadReminders();
  }

  Future<void> checkAndUpdateTriggeredReminders() async {
    final now = DateTime.now();
    
    for (final reminder in _reminders) {
      if (!reminder.isActive) continue;
      
      if (reminder.lastTriggered == null) {
        if (reminder.startTime.isBefore(now)) {
          final updatedReminder = reminder.copyWith(lastTriggered: reminder.startTime);
          await _storageService.updateReminder(updatedReminder);
        }
      } else {
        DateTime nextTrigger = reminder.lastTriggered!;
        while (nextTrigger.isBefore(now)) {
          nextTrigger = nextTrigger.add(reminder.repeatDuration);
        }
        
        if (nextTrigger.isAfter(now)) {
          DateTime checkTime = reminder.lastTriggered!.add(reminder.repeatDuration);
          while (checkTime.isBefore(now)) {
            final updatedReminder = reminder.copyWith(lastTriggered: checkTime);
            await _storageService.updateReminder(updatedReminder);
            checkTime = checkTime.add(reminder.repeatDuration);
          }
        }
      }
    }
    
    await _loadReminders();
  }

  List<Category> getCategoriesByType(CategoryType type) {
    return _categories.where((Category category) => category.type == type).toList();
  }

  List<Entry> getRecordsByCategory(int categoryId) {
    return _entries.where((Entry entry) => entry.categoryId == categoryId).toList();
  }

  List<Reminder> getRemindersByRecord(int recordId) {
    return _reminders.where((Reminder reminder) => reminder.recordId == recordId).toList();
  }

  List<Reminder> getIndependentReminders() {
    return _reminders.where((Reminder reminder) => reminder.recordId == null).toList();
  }

  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((Category category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  Entry? getRecordById(int id) {
    try {
      return _entries.firstWhere((Entry entry) => entry.id == id);
    } catch (e) {
      return null;
    }
  }

  Reminder? getReminderById(int id) {
    try {
      return _reminders.firstWhere((Reminder reminder) => reminder.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> refreshData() async {
    await _loadAllData();
  }

  Future<void> retryInitialization() async {
    _isInitialized = false;
    _initializationError = null;
    notifyListeners();
    await _initialize();
  }
}
