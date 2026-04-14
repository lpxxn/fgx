import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/weather_providers.dart';

/// 天气功能页
/// 演示要点：
/// 1. StateProvider 管理城市选择
/// 2. FutureProvider.autoDispose 加载异步数据
/// 3. StreamProvider.autoDispose 实时数据流
/// 4. 跨 Provider 依赖（realtimeTempProvider 依赖 weatherProvider）
/// 5. autoDispose：城市切换时旧数据自动销毁
class WeatherPage extends ConsumerWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    // 监听选中城市
    final selectedCity = ref.watch(selectedCityProvider);
    // 监听天气数据（FutureProvider 返回 AsyncValue）
    final weatherAsync = ref.watch(weatherProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== 城市选择区域 =====
          _buildCitySelector(context, ref, selectedCity, colorScheme),
          const SizedBox(height: 16),

          // ===== 天气数据区域（处理 AsyncValue 三种状态）=====
          weatherAsync.when(
            // 加载中状态
            loading: () => _buildLoadingCard(selectedCity),
            // 错误状态
            error: (error, stack) => _buildErrorCard(error, ref),
            // 数据加载成功
            data: (weather) => Column(
              children: [
                // 主要天气卡片
                _buildWeatherCard(weather, colorScheme),
                const SizedBox(height: 16),
                // 实时温度卡片（依赖 StreamProvider）
                _buildRealtimeTempCard(ref, colorScheme),
                const SizedBox(height: 16),
                // 详细信息卡片
                _buildDetailCard(weather, colorScheme),
              ],
            ),
          ),

          const SizedBox(height: 16),
          // Provider 原理说明
          _buildExplanationCard(colorScheme),
        ],
      ),
    );
  }

  /// 构建城市选择器
  Widget _buildCitySelector(
    BuildContext context,
    WidgetRef ref,
    String selectedCity,
    ColorScheme colorScheme,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_city, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '选择城市',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 城市选择按钮组
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableCities.map((city) {
                final isSelected = city == selectedCity;
                return ChoiceChip(
                  label: Text(city),
                  selected: isSelected,
                  onSelected: (_) {
                    // 更新选中城市（会触发 weatherProvider 重新请求）
                    ref.read(selectedCityProvider.notifier).state = city;
                  },
                  selectedColor: colorScheme.primaryContainer,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// 加载中状态卡片
  Widget _buildLoadingCard(String city) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              '正在获取 $city 的天气数据...',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              '（模拟 API 延迟约 2 秒）',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// 错误状态卡片
  Widget _buildErrorCard(Object error, WidgetRef ref) {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 8),
            Text('加载失败：$error'),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => ref.invalidate(weatherProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }

  /// 主要天气卡片
  Widget _buildWeatherCard(WeatherData weather, ColorScheme colorScheme) {
    // 根据天气类型选择图标和颜色
    final (icon, bgColor) = _getWeatherIconAndColor(weather.weather);

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weather.city,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weather.weather,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                // 天气图标（用 Icon widget 模拟）
                Icon(icon, size: 64, color: Colors.white),
              ],
            ),
            const SizedBox(height: 16),
            // 温度大字显示
            Text(
              '${weather.temperature.toStringAsFixed(1)}°C',
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 实时温度卡片（StreamProvider）
  Widget _buildRealtimeTempCard(WidgetRef ref, ColorScheme colorScheme) {
    // 监听实时温度 Stream
    final realtimeTemp = ref.watch(realtimeTempProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.thermostat, color: colorScheme.secondary, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '实时温度监控',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    '每 3 秒随机 ±1 度波动（StreamProvider）',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            // 显示 Stream 数据
            realtimeTemp.when(
              loading: () => const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (_, __) => const Icon(Icons.error, color: Colors.red),
              data: (temp) => Text(
                '${temp.toStringAsFixed(1)}°C',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 详细天气信息卡片
  Widget _buildDetailCard(WeatherData weather, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '详细信息',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DetailItem(
                    icon: Icons.water_drop,
                    label: '湿度',
                    value: '${weather.humidity}%',
                    color: Colors.blue,
                  ),
                ),
                Expanded(
                  child: _DetailItem(
                    icon: Icons.air,
                    label: '风速',
                    value: '${weather.windSpeed} km/h',
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Provider 原理说明卡片
  Widget _buildExplanationCard(ColorScheme colorScheme) {
    return Card(
      color: colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: colorScheme.primary, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Provider 联动原理',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '• selectedCityProvider (StateProvider)\n'
              '  └─ 存储选中城市，切换城市时触发下游更新\n\n'
              '• weatherProvider (FutureProvider.autoDispose)\n'
              '  └─ 依赖 selectedCityProvider\n'
              '  └─ 城市变化时自动重新请求\n'
              '  └─ autoDispose: 无监听者时自动销毁\n\n'
              '• realtimeTempProvider (StreamProvider.autoDispose)\n'
              '  └─ 依赖 weatherProvider 获取基础温度\n'
              '  └─ 每 3 秒发出新的温度值',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  /// 根据天气描述返回对应的图标和背景色
  (IconData, Color) _getWeatherIconAndColor(String weather) {
    if (weather.contains('晴')) {
      return (Icons.wb_sunny, Colors.orange);
    } else if (weather.contains('雨')) {
      return (Icons.umbrella, Colors.indigo);
    } else if (weather.contains('多云') || weather.contains('阴')) {
      return (Icons.cloud, Colors.blueGrey);
    } else if (weather.contains('雪')) {
      return (Icons.ac_unit, Colors.lightBlue);
    } else {
      return (Icons.wb_cloudy, Colors.grey);
    }
  }
}

// ===== 详细信息子组件 =====

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
