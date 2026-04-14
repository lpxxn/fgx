import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_routes.dart';
import 'pages/detail_page.dart';
import 'pages/home_page.dart';
import 'pages/second_page.dart';

void main() {
  runApp(const MyApp());
}

/// 使用 [GetMaterialApp] 替代 [MaterialApp]，才能使用 GetX 的路由与上下文扩展 API。
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'fgx — GetX 教程示例',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.home,
      getPages: [
        GetPage(name: AppRoutes.home, page: () => const HomePage()),
        GetPage(name: AppRoutes.second, page: () => const SecondPage()),
        GetPage(name: AppRoutes.detail, page: () => const DetailPage()),
      ],
    );
  }
}
