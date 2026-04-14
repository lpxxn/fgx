# Riverpod 系统学习计划 — 设计文档

**日期：** 2026-04-14  
**项目：** fgx（Flutter Get X / Riverpod Tour）  
**分支：** claude-river-tour  

---

## 背景与目标

学习者是 Flutter 初学者，具备 Dart 基础语法知识（变量、函数、类），但对 async/await 和 Stream 尚不熟悉。目标是**深入掌握** Riverpod，不仅能在日常项目中使用，还要理解原理，能处理复杂场景（缓存、依赖注入、测试）。

---

## 产出形式

**两者结合：**
1. **可运行的 Flutter Demo App** — 多页面应用，每个知识点对应一个交互式示例页面，可直接运行、修改、观察效果
2. **配套 Markdown 文档** — 每个章节一份文档，包含原理讲解 + 完整代码 + 注意事项

---

## 学习路线：渐进式混合（三大阶段 + 进阶层）

### 第一阶段：前置基础（Dart 补强）

在接触 Riverpod 之前，先补足异步编程基础，因为 `FutureProvider` 和 `StreamProvider` 都依赖这些概念。

| 章节 | 内容 | Demo 说明 |
|------|------|-----------|
| 1.1 | `Future` 与 `async/await` | 模拟网络请求，展示加载中 / 成功 / 失败三种状态 |
| 1.2 | `Stream` 基础 | 实时计时器 + Stream 数据流可视化（每秒推送一个数字） |
| 1.3 | 为什么需要状态管理 | 用 `setState` 演示多层组件传参的痛点，引出状态管理的必要性 |

---

### 第二阶段：Riverpod 核心（逐类型击破）

每种 Provider 类型对应独立的示例页面，从最简单到最复杂依次递进。

| 章节 | Provider 类型 | 适用场景 | Demo 说明 |
|------|--------------|---------|-----------|
| 2.1 | 项目初始化 | 安装依赖、`ProviderScope` 配置、`ConsumerWidget` vs `ConsumerStatefulWidget` | Hello Riverpod：显示一段来自 Provider 的文本 |
| 2.2 | `Provider` | 只读值、常量、派生计算值 | 应用主题色 / 配置信息 / 过滤后的列表 |
| 2.3 | `StateProvider` | 简单可变状态（单个值） | 计数器、明暗主题切换开关 |
| 2.4 | `FutureProvider` | 单次异步数据加载 | 从模拟 API 获取用户信息，展示 AsyncValue 的三种状态 |
| 2.5 | `StreamProvider` | 持续的实时数据流 | 实时"股票价格"模拟（每秒随机波动） |
| 2.6 | `NotifierProvider` | 复杂同步状态（多字段/多操作） | 购物车：添加、删除、修改数量、计算总价 |
| 2.7 | `AsyncNotifierProvider` | 复杂异步状态（含加载/错误处理） | 分页列表：加载更多、下拉刷新、错误重试 |
| 2.8 | `ref` 三剑客 | `ref.watch` / `ref.read` / `ref.listen` 的区别与正确使用时机 | 交互式对比演示：三种方式的响应行为差异 |

**`AsyncValue` 处理模式**（贯穿 2.4、2.5、2.7）：
```dart
ref.watch(myProvider).when(
  data: (data) => Text(data.toString()),
  loading: () => CircularProgressIndicator(),
  error: (err, stack) => Text('错误：$err'),
);
```

---

### 第三阶段：实战项目（综合运用）

构建一个 **Todo + 天气** 综合 Demo App，将前两阶段的知识组合运用。

| 功能模块 | 涉及的 Riverpod 知识点 |
|---------|----------------------|
| Todo 增删改查 | `NotifierProvider` 管理列表状态 |
| 筛选 Todo（全部/未完成/已完成） | `StateProvider` + `Provider`（派生过滤列表） |
| 天气查询（模拟 API） | `FutureProvider`、错误处理、loading 状态 |
| 实时天气刷新 | `StreamProvider` + `autoDispose` |
| 多 Provider 组合 | 天气 Provider 依赖城市选择 Provider（`ref.watch` 跨 Provider 联动） |

---

### 第四阶段：进阶深入

| 章节 | 内容 | 关键概念 |
|------|------|---------|
| 4.1 | Modifier：`family` | 带参数的 Provider，按 ID 请求不同数据（如用户详情页） |
| 4.2 | Modifier：`autoDispose` | Provider 自动销毁机制、内存管理、避免内存泄漏 |
| 4.3 | Provider 组合与依赖注入 | 用 Riverpod 替代 Service Locator，构建可测试的依赖树 |
| 4.4 | `ProviderObserver` | 全局监听 Provider 状态变化，用于日志记录和调试 |
| 4.5 | 测试 | 用 `ProviderContainer` 做单元测试，用 `overrides` mock Provider |
| 4.6 | 代码生成 | `riverpod_generator` + `@riverpod` 注解，消除样板代码 |
| 4.7 | 架构模式 | Repository 模式 + Riverpod 分层架构（UI → Notifier → Repository → Data Source） |

---

## Demo App 导航结构

```
首页（章节目录列表）
├── 第一阶段：前置基础
│   ├── 1.1 Future & async/await
│   ├── 1.2 Stream 基础
│   └── 1.3 为什么需要状态管理
├── 第二阶段：核心 Provider
│   ├── 2.1 项目初始化
│   ├── 2.2 Provider（只读）
│   ├── 2.3 StateProvider（简单状态）
│   ├── 2.4 FutureProvider（异步加载）
│   ├── 2.5 StreamProvider（实时数据）
│   ├── 2.6 NotifierProvider（复杂同步状态）
│   ├── 2.7 AsyncNotifierProvider（复杂异步状态）
│   └── 2.8 ref.watch / ref.read / ref.listen
├── 第三阶段：实战项目
│   └── Todo + 天气综合 App
└── 第四阶段：进阶深入
    ├── 4.1 family modifier
    ├── 4.2 autoDispose modifier
    ├── 4.3 依赖注入
    ├── 4.4 ProviderObserver
    ├── 4.5 测试
    ├── 4.6 代码生成（riverpod_generator）
    └── 4.7 架构模式
```

---

## 技术栈

**运行环境：** Flutter 3.x（稳定版）/ Dart 3.x，目标平台为 **移动端（iOS + Android）**，同时兼容 Flutter Web（用于快速预览）。

| 依赖 | 版本要求 | 用途 |
|------|---------|------|
| Flutter SDK | ^3.22.x | 框架本体 |
| Dart SDK | ^3.4.x | 语言运行时（Flutter SDK 附带） |
| `flutter_riverpod` | ^2.6.x | 核心状态管理库 |
| `riverpod_annotation` | ^2.x | 代码生成注解（第四阶段） |
| `riverpod_generator` | ^2.x | 代码生成器（第四阶段） |
| `build_runner` | ^2.x | 代码生成运行工具 |
| `flutter_test` | SDK 自带 | 测试框架 |

---

## 文档组织结构

```
docs/
└── riverpod/
    ├── 01-future-async-await.md
    ├── 02-stream-basics.md
    ├── 03-why-state-management.md
    ├── 04-project-setup.md
    ├── 05-provider.md
    ├── 06-state-provider.md
    ├── 07-future-provider.md
    ├── 08-stream-provider.md
    ├── 09-notifier-provider.md
    ├── 10-async-notifier-provider.md
    ├── 11-ref-watch-read-listen.md
    ├── 12-practice-todo-weather.md
    ├── 13-family-modifier.md
    ├── 14-autodispose-modifier.md
    ├── 15-dependency-injection.md
    ├── 16-provider-observer.md
    ├── 17-testing.md
    ├── 18-code-generation.md
    └── 19-architecture-patterns.md
```

---

## 成功标准

学习完成后，学习者应能够：
1. 选择正确的 Provider 类型处理各种状态场景
2. 熟练使用 `ref.watch` / `ref.read` / `ref.listen`，知道各自的使用时机
3. 用 `family` 和 `autoDispose` 处理参数化和生命周期问题
4. 用 Riverpod 构建可测试的分层架构
5. 使用 `riverpod_generator` 减少样板代码
