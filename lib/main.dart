import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'quiz_screen.dart';

import 'level_select_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Directory appDir =
      await getApplicationSupportDirectory(); // app_data kiểu "support"
  Hive.init(appDir.path); // khởi tạo Hive tại app_data
  await Hive.openBox('mathBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toán Vui Hive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo, fontFamily: 'Roboto'),
      home: const LevelSelectScreen(),
    );
  }
}
