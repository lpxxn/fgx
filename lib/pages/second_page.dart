import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 第二页：演示返回与可选结果（result）。
class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('第二页')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('这是 SecondPage。\n演示 Get.back / 匿名路由 / 命名路由均可到达。'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Get.back(result: '来自 SecondPage 的返回值'),
              child: const Text('Get.back(result: ...)'),
            ),
          ],
        ),
      ),
    );
  }
}
