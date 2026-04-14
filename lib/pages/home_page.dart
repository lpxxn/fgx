import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app_routes.dart';
import 'detail_page.dart';
import 'second_page.dart';

/// 第 1 阶段：导航入口页（暂不引入 Controller / 响应式）。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX 第 1 阶段 — 导航'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('匿名路由', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () async {
              final result = await Get.to<String>(() => const SecondPage());
              if (result != null) {
                Get.snackbar('收到返回值', result);
              }
            },
            child: const Text('Get.to(() => SecondPage) — 推入新页，可 await result'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Get.to(() => const SecondPage()),
            child: const Text('同上（不 await result）'),
          ),
          const Divider(height: 32),
          Text('命名路由', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: () => Get.toNamed(AppRoutes.second),
            child: const Text('Get.toNamed(${AppRoutes.second})'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: () => Get.toNamed(
              AppRoutes.detail,
              arguments: const DetailArgs(id: 42, title: '演示标题'),
            ),
            child: const Text('Get.toNamed(detail) + arguments'),
          ),
          const Divider(height: 32),
          Text('替换栈（谨慎使用）', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Get.off：关闭当前并打开新页（无法返回上一页）。\n'
            'Get.offAll：清空栈再打开（常用于退出登录回到登录页）。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Get.off(() => const SecondPage()),
            child: const Text('Get.off(() => SecondPage)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Get.offAll(() => const HomePage()),
            child: const Text('Get.offAll(() => HomePage) — 清空栈回首页'),
          ),
        ],
      ),
    );
  }
}
