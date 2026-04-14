import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ===== WeatherData 模型 =====

/// 天气数据模型
class WeatherData {
  final String city; // 城市名
  final double temperature; // 温度（摄氏度）
  final String weather; // 天气描述（晴、多云、雨等）
  final int humidity; // 湿度（百分比）
  final double windSpeed; // 风速（km/h）

  const WeatherData({
    required this.city,
    required this.temperature,
    required this.weather,
    required this.humidity,
    required this.windSpeed,
  });
}

// ===== 可选城市列表 =====

/// 支持查询天气的城市列表
const List<String> availableCities = ['北京', '上海', '广州', '深圳', '成都'];

// ===== 城市选择 Provider =====

/// 存储当前选中的城市，默认为"北京"
final selectedCityProvider = StateProvider<String>((ref) => '北京');

// ===== 模拟天气数据 =====

/// 根据城市返回不同的模拟天气数据（模拟 API 调用）
Future<WeatherData> _fetchWeatherData(String city) async {
  // 模拟网络延迟 2 秒
  await Future.delayed(const Duration(seconds: 2));

  // 不同城市返回不同的模拟数据
  final weatherMap = {
    '北京': WeatherData(
      city: '北京',
      temperature: 22.5,
      weather: '晴',
      humidity: 45,
      windSpeed: 12.0,
    ),
    '上海': WeatherData(
      city: '上海',
      temperature: 28.0,
      weather: '多云',
      humidity: 72,
      windSpeed: 8.5,
    ),
    '广州': WeatherData(
      city: '广州',
      temperature: 32.5,
      weather: '阵雨',
      humidity: 88,
      windSpeed: 6.0,
    ),
    '深圳': WeatherData(
      city: '深圳',
      temperature: 31.0,
      weather: '晴转多云',
      humidity: 80,
      windSpeed: 10.0,
    ),
    '成都': WeatherData(
      city: '成都',
      temperature: 19.5,
      weather: '阴',
      humidity: 65,
      windSpeed: 4.5,
    ),
  };

  return weatherMap[city] ??
      WeatherData(
        city: city,
        temperature: 20.0,
        weather: '未知',
        humidity: 50,
        windSpeed: 5.0,
      );
}

// ===== 天气数据 Provider =====

/// 使用 FutureProvider.autoDispose 加载天气数据
/// autoDispose：当没有监听者时自动销毁，城市切换时旧 Provider 自动销毁，释放内存
/// 依赖 selectedCityProvider，当城市变化时自动重新请求
final weatherProvider = FutureProvider.autoDispose<WeatherData>((ref) async {
  // 监听选中城市（当城市变化时，这个 Provider 会自动重新执行）
  final city = ref.watch(selectedCityProvider);
  // 获取天气数据
  return _fetchWeatherData(city);
});

// ===== 实时温度 StreamProvider =====

/// 模拟实时温度变化（每3秒随机 ±1 度波动）
/// 依赖 weatherProvider 获取初始温度
/// autoDispose：页面退出时自动停止 Stream，避免内存泄漏
final realtimeTempProvider = StreamProvider.autoDispose<double>((ref) async* {
  // 等待天气数据加载完成，获取基础温度
  final weatherAsync = ref.watch(weatherProvider);

  // 如果天气数据还在加载，使用默认值
  final baseTemp = weatherAsync.maybeWhen(
    data: (data) => data.temperature,
    orElse: () => 25.0,
  );

  final random = Random();
  double currentTemp = baseTemp;

  // 每3秒发出一次温度数据
  while (true) {
    yield currentTemp;
    await Future.delayed(const Duration(seconds: 3));
    // 随机 ±1 度波动
    final delta = (random.nextDouble() * 2 - 1); // -1.0 到 1.0
    currentTemp = baseTemp + delta;
    // 保留一位小数
    currentTemp = double.parse(currentTemp.toStringAsFixed(1));
  }
});
