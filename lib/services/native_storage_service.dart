import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/record.dart';
import '../models/reminder.dart';
import '../models/user.dart';
import 'storage_service.dart';

class NativeStorageService implements StorageService {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  Future<void> init() async {
    await _databaseHelper.database;
  }

  @override
  Future<void> close() async {
    await _databaseHelper.close();
  }

  @override
  Future<int> insertUser(User user) {
    return _databaseHelper.insertUser(user);
  }

  @override
  Future<User?> getUserById(int id) {
    return _databaseHelper.getUserById(id);
  }

  @override
  Future<User?> getUserByUsername(String username) {
    return _databaseHelper.getUserByUsername(username);
  }

  @override
  Future<int> updateUser(User user) {
    return _databaseHelper.updateUser(user);
  }

  @override
  Future<int> deleteUser(int id) {
    return _databaseHelper.deleteUser(id);
  }

  @override
  Future<int> insertCategory(Category category) {
    return _databaseHelper.insertCategory(category);
  }

  @override
  Future<List<Category>> getCategories() {
    return _databaseHelper.getCategories();
  }

  @override
  Future<List<Category>> getCategoriesByType(CategoryType type) {
    return _databaseHelper.getCategoriesByType(type);
  }

  @override
  Future<List<Category>> getCategoriesByUser(int? userId) {
    return _databaseHelper.getCategoriesByUser(userId);
  }

  @override
  Future<int> updateCategory(Category category) {
    return _databaseHelper.updateCategory(category);
  }

  @override
  Future<int> deleteCategory(int id) {
    return _databaseHelper.deleteCategory(id);
  }

  @override
  Future<int> insertRecord(Record record) {
    return _databaseHelper.insertRecord(record);
  }

  @override
  Future<List<Record>> getRecords() {
    return _databaseHelper.getRecords();
  }

  @override
  Future<List<Record>> getRecordsByCategory(int categoryId) {
    return _databaseHelper.getRecordsByCategory(categoryId);
  }

  @override
  Future<List<Record>> getRecordsByUser(int? userId) {
    return _databaseHelper.getRecordsByUser(userId);
  }

  @override
  Future<Record?> getRecordById(int id) {
    return _databaseHelper.getRecordById(id);
  }

  @override
  Future<int> updateRecord(Record record) {
    return _databaseHelper.updateRecord(record);
  }

  @override
  Future<int> deleteRecord(int id) {
    return _databaseHelper.deleteRecord(id);
  }

  @override
  Future<int> insertReminder(Reminder reminder) {
    return _databaseHelper.insertReminder(reminder);
  }

  @override
  Future<List<Reminder>> getReminders() {
    return _databaseHelper.getReminders();
  }

  @override
  Future<List<Reminder>> getActiveReminders() {
    return _databaseHelper.getActiveReminders();
  }

  @override
  Future<List<Reminder>> getRemindersByRecord(int recordId) {
    return _databaseHelper.getRemindersByRecord(recordId);
  }

  @override
  Future<List<Reminder>> getRemindersByUser(int? userId) {
    return _databaseHelper.getRemindersByUser(userId);
  }

  @override
  Future<List<Reminder>> getIndependentRemindersByUser(int? userId) {
    return _databaseHelper.getIndependentRemindersByUser(userId);
  }

  @override
  Future<int> updateReminder(Reminder reminder) {
    return _databaseHelper.updateReminder(reminder);
  }

  @override
  Future<int> deleteReminder(int id) {
    return _databaseHelper.deleteReminder(id);
  }
}
