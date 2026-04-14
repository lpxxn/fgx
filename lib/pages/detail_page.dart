import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 通过 [Get.toNamed] 的 [arguments] 传入的简单数据载体。
class DetailArgs {
  const DetailArgs({required this.id, required this.title});

  final int id;
  final String title;
}

class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    final DetailArgs? detail = args is DetailArgs ? args : null;

    return Scaffold(
      appBar: AppBar(title: const Text('详情（命名路由 + 参数）')),
      body: Center(
        child: detail == null
            ? const Text('未收到 arguments，请从首页按钮进入。')
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('id: ${detail.id}', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(detail.title),
                ],
              ),
      ),
    );
  }
}
