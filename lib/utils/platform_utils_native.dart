import 'dart:io' show Platform;

import '../services/native_storage_service.dart';
import '../services/storage_service.dart';

bool get isWeb => false;
bool get isMobile => Platform.isAndroid || Platform.isIOS;
bool get isDesktop => Platform.isWindows || Platform.isMacOS || Platform.isLinux;
bool get isAndroid => Platform.isAndroid;
bool get isIOS => Platform.isIOS;
bool get isWindows => Platform.isWindows;
bool get isMacOS => Platform.isMacOS;
bool get isLinux => Platform.isLinux;

StorageService createStorageService() => NativeStorageService();
