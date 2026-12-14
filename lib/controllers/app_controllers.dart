import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Selected tab of the bottom navigation bar.
class NavController extends GetxController {
  final index = 0.obs;
  void goTo(int i) => index.value = i;
}

/// Light / dark mode, remembered between launches.
class ThemeController extends GetxController {
  static const _key = 'dark_mode';
  final GetStorage _box = GetStorage();

  late final isDark = (_box.read<bool>(_key) ?? false).obs;

  ThemeMode get themeMode => isDark.value ? ThemeMode.dark : ThemeMode.light;

  void toggle() {
    isDark.value = !isDark.value;
    _box.write(_key, isDark.value);
    Get.changeThemeMode(themeMode);
  }
}
