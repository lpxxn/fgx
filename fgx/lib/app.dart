import 'package:flutter/material.dart';
import 'pages/home_page.dart';

/// 应用根 Widget
/// 配置 MaterialApp：主题、路由等全局设置
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Riverpod 学习 Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 使用 Material 3 设计语言
        useMaterial3: true,
        // 以靛蓝色为种子色生成完整的颜色方案
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5), // 靛蓝色
          brightness: Brightness.light,
        ),
        // AppBar 主题
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
        // 卡片主题
        cardTheme: const CardThemeData(
          elevation: 3,
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        // 输入框主题
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      // 深色主题
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
        cardTheme: const CardThemeData(
          elevation: 3,
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
      ),
      // 跟随系统主题
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}
