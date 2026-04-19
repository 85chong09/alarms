import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/record.dart';
import '../models/reminder.dart';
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
  Future<int> updateReminder(Reminder reminder) {
    return _databaseHelper.updateReminder(reminder);
  }

  @override
  Future<int> deleteReminder(int id) {
    return _databaseHelper.deleteReminder(id);
  }
}
