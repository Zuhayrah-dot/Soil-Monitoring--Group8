import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'services/api_service.dart';

// ===== THEME PROVIDER =====
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}

// ===== MAIN =====
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const SoilApp(),
    ),
  );
}

// ===== SOIL APP =====
class SoilApp extends StatelessWidget {
  const SoilApp({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Soil Monitor',
          themeMode: themeProvider.themeMode,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: const Color(0xFF556B2F),
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
            cardColor: Colors.white,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.black87, fontSize: 14),
              titleLarge: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
              titleMedium: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFF556B2F))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFF8F9779), width: 2)),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF556B2F),
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            dataTableTheme: const DataTableThemeData(
              headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF556B2F), fontSize: 14),
              dataTextStyle: TextStyle(color: Colors.black87, fontSize: 14),
              dataRowHeight: 52,
              headingRowHeight: 56,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFF556B2F),
            scaffoldBackgroundColor: const Color(0xFF121310),
            cardColor: const Color(0xFF1E1F1C),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
              titleLarge: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
              titleMedium: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1F1C),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFF556B2F))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFF8F9779), width: 2)),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF556B2F),
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            dataTableTheme: const DataTableThemeData(
              headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4D7C7), fontSize: 14),
              dataTextStyle: TextStyle(color: Colors.white70, fontSize: 14),
              dataRowHeight: 52,
              headingRowHeight: 56,
            ),
          ),
          home: const SoilHome(),
        );
      },
    );
  }
}

// ===== MODELS =====
class CropRange {
  final String cropName;
  final Map<String, List<double>> ranges;
  CropRange({required this.cropName, required this.ranges});
  factory CropRange.fromJson(Map<String, dynamic> json) {
    return CropRange(
      cropName: json['crop_name'],
      ranges: {
        'moisture': [json['moisture_min'].toDouble(), json['moisture_max'].toDouble()],
        'temperature': [json['temp_min'].toDouble(), json['temp_max'].toDouble()],
        'ph': [json['ph_min'].toDouble(), json['ph_max'].toDouble()],
        'conductivity': [json['ec_min'].toDouble(), json['ec_max'].toDouble()],
        'nitrogen': [json['n_min'].toDouble(), json['n_max'].toDouble()],
        'phosphorus': [json['p_min'].toDouble(), json['p_max'].toDouble()],
        'potassium': [json['k_min'].toDouble(), json['k_max'].toDouble()],
      },
    );
  }
}

class WeeklyAverage {
  final double moisture;
  final double temperature;
  final double ph;
  final double conductivity;
  final double nitrogen;
  final double phosphorus;
  final double potassium;
  WeeklyAverage({
    required this.moisture,
    required this.temperature,
    required this.ph,
    required this.conductivity,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
  });
  factory WeeklyAverage.fromJson(Map<String, dynamic> json) {
    return WeeklyAverage(
      moisture: (json['avg_moisture'] as num?)?.toDouble() ?? 0.0,
      temperature: (json['avg_temperature'] as num?)?.toDouble() ?? 0.0,
      ph: (json['avg_ph'] as num?)?.toDouble() ?? 0.0,
      conductivity: (json['avg_ec'] as num?)?.toDouble() ?? 0.0,
      nitrogen: (json['avg_nitrogen'] as num?)?.toDouble() ?? 0.0,
      phosphorus: (json['avg_phosphorus'] as num?)?.toDouble() ?? 0.0,
      potassium: (json['avg_potassium'] as num?)?.toDouble() ?? 0.0,
    );
  }
  Map<String, double> toMap() => {
        'moisture': moisture,
        'temperature': temperature,
        'ph': ph,
        'conductivity': conductivity,
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'potassium': potassium,
      };
}

// ===== SOIL HOME =====
class SoilHome extends StatefulWidget {
  const SoilHome({super.key});
  @override
  State<SoilHome> createState() => _SoilHomeState();
}

class _SoilHomeState extends State<SoilHome> {
  String? selectedCrop;
  List<String> cropNames = [];
  Map<String, CropRange> cropRanges = {};
  Map<String, dynamic>? liveData;
  Map<String, double>? weeklyAverageMap;
  bool _isLoading = true;
  Timer? _pollingTimer;

  static const Set<String> sensorFields = {
    'moisture',
    'temperature',
    'ph',
    'nitrogen',
    'phosphorus',
    'potassium',
    'conductivity',
    'humidity',
    'light',
    'salinity'
  };

  final Map<String, String> _paramHelpTexts = {
    'moisture': 'Soil moisture (%) – how wet the soil is. Critical for root health.',
    'temperature': 'Soil temperature (°C) – affects seed germination and microbial activity.',
    'ph': 'Soil pH (0–14) – measures acidity/alkalinity. Most crops prefer 6.0–7.5.',
    'conductivity': 'Electrical Conductivity (EC) – indicates salinity. High EC harms roots.',
    'nitrogen': 'Nitrogen (N) – key for leaf growth. Deficiency causes yellowing.',
    'phosphorus': 'Phosphorus (P) – vital for root and flower development.',
    'potassium': 'Potassium (K) – improves disease resistance and fruit quality.',
    'humidity': 'Air humidity (%) around the sensor.',
    'light': 'Light intensity (lux) – affects photosynthesis if measuring near canopy.',
    'salinity': 'Salt content in soil – high levels reduce water uptake by plants.',
  };

  @override
  void initState() {
    super.initState();
    _loadAllData();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      fetchLiveData();
    });
  }

  Future<void> _loadAllData() async {
    try {
      await Future.wait([
        _fetchCropRanges(),
        _fetchWeeklyAverage(),
        fetchLiveData(),
      ]);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error loading  $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchWeeklyAverage() async {
    final response = await ApiService.get(ApiService.weeklyAverage);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is Map && data['items'] is List && data['items'].isNotEmpty) {
        final item = data['items'][0] as Map<String, dynamic>;
        final weekly = WeeklyAverage.fromJson(item);
        weeklyAverageMap = weekly.toMap();
      }
    }
  }

  Future<void> _fetchCropRanges() async {
    final response = await ApiService.get(ApiService.cropRanges);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is Map && data['items'] is List) {
        final crops = (data['items'] as List)
            .map((item) => CropRange.fromJson(item as Map<String, dynamic>))
            .toList();
        cropRanges = {for (var c in crops) c.cropName: c};
        cropNames = crops.map((c) => c.cropName).toList();
        if (selectedCrop == null && cropNames.isNotEmpty) {
          selectedCrop = cropNames[0];
        }
      }
    }
  }

  double _parseNum(dynamic value) {
    if (value == null) return 0.0;
    final str = value.toString();
    return double.tryParse(str) ?? 0.0;
  }

  Future<void> fetchLiveData() async {
    try {
      final response = await ApiService.get(ApiService.soilLive);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map && data['items'] is List && data['items'].isNotEmpty) {
          final raw = data['items'][0] as Map<String, dynamic>;
          final Map<String, dynamic> mapped = {
            'moisture': _parseNum(raw['moisture']),
            'temperature': _parseNum(raw['temperature']),
            'ph': _parseNum(raw['ph']),
            'nitrogen': _parseNum(raw['nitrogen']),
            'phosphorus': _parseNum(raw['phosphorus']),
            'potassium': _parseNum(raw['potassium']),
            'conductivity': _parseNum(raw['ec']),
          };
          if (raw.containsKey('humidity')) mapped['humidity'] = _parseNum(raw['humidity']);
          if (raw.containsKey('light')) mapped['light'] = _parseNum(raw['light']);
          if (raw.containsKey('salinity')) mapped['salinity'] = _parseNum(raw['salinity']);
          if (mounted) {
            setState(() {
              liveData = mapped;
            });
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to fetch live  $e")));
      }
    }
  }

  String _getRecommendation(String param, double value) {
    final range = cropRanges[selectedCrop!]?.ranges[param];
    if (range == null) return "No guidance available.";
    if (value < range[0]) {
      switch (param) {
        case 'moisture':
          return "💧 Increase irrigation to avoid drought stress.";
        case 'temperature':
          return "🌡️ Soil too cold. Consider mulching or row covers.";
        case 'ph':
          return "🪨 Add agricultural lime to raise pH.";
        case 'nitrogen':
          return "🌱 Apply nitrogen fertilizer (e.g., urea or compost).";
        case 'phosphorus':
          return "🪴 Use bone meal or rock phosphate to boost P.";
        case 'potassium':
          return "🌾 Add wood ash or potassium sulfate.";
        case 'conductivity':
          return "🚰 Leach soil with clean water to reduce salinity.";
        default:
          return "Add appropriate amendment for this nutrient.";
      }
    } else if (value > range[1]) {
      switch (param) {
        case 'moisture':
          return "⚠️ Reduce watering. Improve drainage to prevent root rot.";
        case 'temperature':
          return "🔥 Soil too hot. Use shade cloth or mulch to cool.";
        case 'ph':
          return "🍋 Add elemental sulfur or peat moss to lower pH.";
        case 'nitrogen':
          return "🚫 Excess nitrogen can burn plants. Stop N application.";
        case 'conductivity':
          return "🧂 High salinity! Flush soil and avoid salty fertilizers.";
        default:
          return "Reduce application of this nutrient.";
      }
    }
    return "✅ Levels are optimal. No action needed.";
  }

  void _showDailyAdviceDialog() {
    if (liveData == null || selectedCrop == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No live data available.")));
      return;
    }
    final entries = sensorFields
        .where((key) => liveData!.containsKey(key))
        .map((key) => MapEntry(key, _parseNum(liveData![key])))
        .toList();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Row(
            children: [
              Icon(Icons.lightbulb, color: Theme.of(context).primaryColor),
              const SizedBox(width: 8),
              Text("Daily Advice for $selectedCrop", style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.9),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...entries.map((e) {
                    final value = e.value;
                    final paramName = e.key;
                    final advice = _getRecommendation(paramName, value);
                    return Card(
                      color: Theme.of(context).cardColor,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(_formatParamName(paramName), style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () {
                                    final help = _paramHelpTexts[paramName] ?? "No description available.";
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        backgroundColor: Theme.of(context).cardColor,
                                        title: Text("Info", style: Theme.of(context).textTheme.titleLarge),
                                        content: Text(help, style: Theme.of(context).textTheme.bodyMedium),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx),
                                            child: Text("OK", style: TextStyle(color: Theme.of(context).primaryColor)),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  child: Icon(Icons.info_outline, size: 16, color: Theme.of(context).primaryColor),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text("Reading: ${_formatValue(paramName, value)}", style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 4),
                            Text(advice, style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("Close", style: TextStyle(color: Theme.of(context).primaryColor))),
          ],
        );
      },
    );
  }

  void _showCropSelectorDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Row(
            children: [
              Icon(Icons.agriculture, color: Theme.of(context).primaryColor),
              const SizedBox(width: 8),
              Text("Select Crop", style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: selectedCrop,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                  ),
                ),
                items: cropNames
                    .map((crop) => DropdownMenuItem(value: crop, child: Text(crop, style: Theme.of(context).textTheme.bodyMedium)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => selectedCrop = value);
                    Navigator.pop(context);
                  }
                },
                dropdownColor: Theme.of(context).cardColor,
                iconEnabledColor: Theme.of(context).textTheme.bodyMedium?.color,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showWeeklyAverageDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          title: Row(
            children: [
              Icon(Icons.bar_chart, color: Theme.of(context).primaryColor),
              const SizedBox(width: 8),
              Text("Weekly Average", style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: Theme.of(context).cardColor,
                elevation: 0,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...(weeklyAverageMap?.entries.map((e) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatParamName(e.key), style: Theme.of(context).textTheme.bodyMedium),
                                  Text(_formatValue(e.key, e.value), style: Theme.of(context).textTheme.bodyMedium),
                                ],
                              ),
                            );
                          }).toList() ??
                          [Text("No weekly data", style: Theme.of(context).textTheme.bodyMedium)]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => HistoryScreen(crop: selectedCrop)),
                  );
                },
                icon: const Icon(Icons.history, size: 18),
                label: const Text("View Daily History"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLiveReadingsCards() {
    if (liveData == null || selectedCrop == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 50.0),
          child: Text("Select a crop from the menu to see readings.", style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }
    final entries = sensorFields
        .where((key) => liveData!.containsKey(key))
        .map((key) => MapEntry(key, liveData![key]))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Live Readings for $selectedCrop", style: Theme.of(context).textTheme.titleLarge),
        Divider(color: Theme.of(context).primaryColor, height: 16),
        ...entries.map((e) {
          final value = _parseNum(e.value);
          final paramName = e.key;
          final range = cropRanges[selectedCrop!]?.ranges[paramName];
          String statusText = "No guidance";
          Color statusColor = Colors.blueGrey;
          IconData statusIcon = Icons.info;
          if (range != null) {
            if (value < range[0]) {
              statusText = "Too low";
              statusColor = Colors.orange;
              statusIcon = Icons.warning;
            } else if (value > range[1]) {
              statusText = "Too high";
              statusColor = Colors.red;
              statusIcon = Icons.warning;
            } else {
              statusText = "Ideal";
              statusColor = Colors.green;
              statusIcon = Icons.check_circle;
            }
          }
          return Card(
            color: Theme.of(context).cardColor,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_formatParamName(paramName), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Reading: ${_formatValue(paramName, value)}", style: Theme.of(context).textTheme.bodyMedium),
                      Text(_getIdealRangeText(paramName) ?? "—", style: TextStyle(color: Theme.of(context).primaryColor)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(statusIcon, size: 18, color: statusColor),
                      const SizedBox(width: 6),
                      Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  String _formatParamName(String key) {
    String baseName = key
        .split(RegExp(r'(?=[A-Z])'))
        .map((e) => e[0].toUpperCase() + e.substring(1))
        .join(' ')
        .replaceAll('Ph', 'pH')
        .replaceAll('Ec', 'EC');
    final unit = _getUnitSymbol(key);
    if (unit.isEmpty) {
      return baseName;
    } else {
      return '$baseName ($unit)';
    }
  }

  String _getUnitSymbol(String key) {
    switch (key) {
      case 'moisture':
      case 'humidity':
        return '%';
      case 'temperature':
        return '°C';
      case 'conductivity':
        return 'µS/cm';
      case 'nitrogen':
      case 'phosphorus':
      case 'potassium':
        return 'mg/kg';
      case 'light':
        return 'lux';
      case 'salinity':
        return 'ppt';
      case 'ph':
      default:
        return '';
    }
  }

  String _formatValue(String key, dynamic value) {
    if (value is! num) return '—';
    if (key == 'ph' || key == 'temperature' || key == 'moisture') {
      return value.toStringAsFixed(1);
    }
    return value.toStringAsFixed(0);
  }

  String? _getIdealRangeText(String key) {
    if (selectedCrop == null) return null;
    final range = cropRanges[selectedCrop!]?.ranges[key];
    if (range == null) return null;
    if (key == 'ph') {
      return '${range[0].toStringAsFixed(1)} – ${range[1].toStringAsFixed(1)}';
    }
    return '${range[0].toStringAsFixed(0)} – ${range[1].toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor)),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(" Arc SoilSense"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Live"),
              Tab(text: "Dashboard"),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: fetchLiveData,
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
        drawer: Drawer(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Theme.of(context).cardColor),
                child: Text('Menu',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).primaryColor)),
              ),
              ListTile(
                leading: Icon(Icons.agriculture, color: Theme.of(context).primaryColor),
                title: Text("Select Crop", style: Theme.of(context).textTheme.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  _showCropSelectorDialog();
                },
              ),
              // REMOVED "View Dashboard" from drawer
              ListTile(
                leading: Icon(Icons.bar_chart, color: Theme.of(context).primaryColor),
                title: Text("Weekly Average", style: Theme.of(context).textTheme.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  _showWeeklyAverageDialog();
                },
              ),
              ListTile(
                leading: Icon(Icons.lightbulb, color: Theme.of(context).primaryColor),
                title: Text("Daily Advice", style: Theme.of(context).textTheme.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  _showDailyAdviceDialog();
                },
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Live Readings
            RefreshIndicator(
              onRefresh: () async => await fetchLiveData(),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildLiveReadingsCards(),
                ),
              ),
            ),
            // Tab 2: Dashboard
            DashboardScreen(
              liveData: liveData,
              selectedCrop: selectedCrop,
              cropRanges: cropRanges,
            ),
          ],
        ),
      ),
    );
  }
}

// ===== DASHBOARD SCREEN =====
class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic>? liveData;
  final String? selectedCrop;
  final Map<String, CropRange> cropRanges;
  const DashboardScreen({
    super.key,
    required this.liveData,
    required this.selectedCrop,
    required this.cropRanges,
  });
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String, dynamic>> dailyHistory = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDailyHistory();
  }

  Future<void> _fetchDailyHistory() async {
    try {
      final response = await ApiService.get(ApiService.dailyHistory);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map && data['items'] is List) {
          dailyHistory = (data['items'] as List).map((item) {
            final raw = item as Map<String, dynamic>;
            return {
              'date': raw['date']?.toString() ?? '',
              'moisture': (raw['avg_moisture'] as num?)?.toDouble() ?? 0.0,
              'temperature': (raw['avg_temperature'] as num?)?.toDouble() ?? 0.0,
              'ph': (raw['avg_ph'] as num?)?.toDouble() ?? 0.0,
              'conductivity': (raw['avg_ec'] as num?)?.toDouble() ?? 0.0,
              'nitrogen': (raw['avg_nitrogen'] as num?)?.toDouble() ?? 0.0,
              'phosphorus': (raw['avg_phosphorus'] as num?)?.toDouble() ?? 0.0,
              'potassium': (raw['avg_potassium'] as num?)?.toDouble() ?? 0.0,
            };
          }).toList();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to load history: $e")));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double _parseNum(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Dashboard")),
        body: Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor)),
      );
    }
    if (widget.liveData == null || widget.selectedCrop == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Dashboard")),
        body: Center(
          child: Text("No data available", style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }
    final moisture = _parseNum(widget.liveData!['moisture']);
    final temperature = _parseNum(widget.liveData!['temperature']);
    final ph = _parseNum(widget.liveData!['ph']);
    final conductivity = _parseNum(widget.liveData!['conductivity']);
    final nitrogen = _parseNum(widget.liveData!['nitrogen']);
    final phosphorus = _parseNum(widget.liveData!['phosphorus']);
    final potassium = _parseNum(widget.liveData!['potassium']);
    return Scaffold(
      appBar: AppBar(title: Text("Dashboard - ${widget.selectedCrop}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Weekly Trends", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildLineChart(
              title: "Moisture (%)",
              data: dailyHistory,
              dataKey: 'moisture',
              color: Colors.blue,
              currentValue: moisture,
              rangeKey: 'moisture',
            ),
            const SizedBox(height: 24),
          _buildLineChart(
            title: "Temperature (°C)",
            data: dailyHistory, // ✅ Named parameter
            dataKey: 'temperature',
            color: Colors.orange,
            currentValue: temperature,
            rangeKey: 'temperature',
          ),
            const SizedBox(height: 32),
            Text("Current Levels", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    title: "pH",
                    value: ph.toStringAsFixed(1),
                    icon: Icons.science,
                    color: Colors.purple,
                    rangeKey: 'ph',
                    currentValue: ph,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoCard(
                    title: "Conductivity",
                    value: conductivity.toStringAsFixed(0),
                    unit: "µS/cm",
                    icon: Icons.bolt,
                    color: Colors.teal,
                    rangeKey: 'conductivity',
                    currentValue: conductivity,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text("Nutrients (NPK)", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _buildGauge(title: "Nitrogen (N)", value: nitrogen, unit: "mg/kg", rangeKey: 'nitrogen'),
            const SizedBox(height: 16),
            _buildGauge(title: "Phosphorus (P)", value: phosphorus, unit: "mg/kg", rangeKey: 'phosphorus'),
            const SizedBox(height: 16),
            _buildGauge(title: "Potassium (K)", value: potassium, unit: "mg/kg", rangeKey: 'potassium'),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart({
    required String title,
    required List<Map<String, dynamic>> data,
    required String dataKey,
    required Color color,
    required double currentValue,
    required String rangeKey,
  }) {
    if (data.isEmpty) {
      return Card(
        color: Theme.of(context).cardColor,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              const Center(child: Text("No historical data")),
            ],
          ),
        ),
      );
    }
    final spots = <FlSpot>[];
    final displayData = data.reversed.toList();
    for (int i = 0; i < displayData.length && i < 7; i++) {
      final value = _parseNum(displayData[i][dataKey]);
      spots.add(FlSpot(i.toDouble(), value));
    }
    double minY = 0.0;
    double maxY = 100.0;
    if (rangeKey == 'moisture') {
      minY = 0.0;
      maxY = 100.0;
    } else if (rangeKey == 'temperature') {
      minY = 0.0;
      maxY = 50.0;
    } else {
      final range = widget.cropRanges[widget.selectedCrop]?.ranges[rangeKey];
      minY = range != null ? range[0] * 0.8 : 0.0;
      maxY = range != null ? range[1] * 1.2 : 100.0;
    }
    return Card(
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text("Current: ${currentValue.toStringAsFixed(1)}", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: (maxY - minY) / 5,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Theme.of(context).textTheme.bodyMedium!.color!.withOpacity(0.1),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(0),
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium!.color,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= data.length) return const Text('');
                          return Text(
                            'Day ${value.toInt() + 1}',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium!.color,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey)),
                  minX: 0,
                  maxX: (data.length - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      gradient: LinearGradient(colors: [color, color]),
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(colors: [color.withOpacity(0.3), color.withOpacity(0.3)]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    String unit = "",
    required IconData icon,
    required Color color,
    required String rangeKey,
    required double currentValue,
  }) {
    final range = widget.cropRanges[widget.selectedCrop]?.ranges[rangeKey];
    String status = "No data";
    Color statusColor = Colors.grey;
    if (range != null) {
      if (currentValue < range[0]) {
        status = "Low";
        statusColor = Colors.blue; // ✅ Updated: Low = Blue
      } else if (currentValue > range[1]) {
        status = "High";
        statusColor = Colors.red; // ✅ High = Red
      } else {
        status = "Optimal";
        statusColor = Colors.green; // ✅ Optimal = Green
      }
    }
    return Card(
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              unit.isEmpty ? value : "$value $unit",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w600)),
              ],
            ),
            if (range != null) ...[
              const SizedBox(height: 4),
              Text(
                "Range: ${range[0].toStringAsFixed(1)} - ${range[1].toStringAsFixed(1)}",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ✅ UPDATED _buildGauge — NO 'color' parameter, uses dynamic status color
  Widget _buildGauge({
    required String title,
    required double value,
    required String unit,
    required String rangeKey,
  }) {
    final range = widget.cropRanges[widget.selectedCrop]?.ranges[rangeKey];
    double minRange = 0;
    double maxRange = 100;
    double percentage = 0.5;

    if (range != null) {
      minRange = range[0];
      maxRange = range[1];
      if (value < minRange) {
        percentage = (value / minRange) * 0.5;
      } else if (value > maxRange) {
        percentage = 0.5 + ((value - maxRange) / (maxRange - minRange + 1)) * 0.5;
        percentage = percentage.clamp(0.5, 1.0);
      } else {
        percentage = 0.5 + ((value - minRange) / (maxRange - minRange)) * 0.5;
      }
      percentage = percentage.clamp(0.0, 1.0);
    }

    String status;
    Color ringColor;
    if (range == null) {
      status = "No data";
      ringColor = Colors.grey;
    } else if (value < minRange) {
      status = "Low";
      ringColor = Colors.blue; // ✅ Blue for low
    } else if (value > maxRange) {
      status = "High";
      ringColor = Colors.red; // ✅ Red for high
    } else {
      status = "Optimal";
      ringColor = Colors.green; // ✅ Green for optimal
    }

    return Card(
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 120,
                            width: 120,
                            child: CircularProgressIndicator(
                              value: percentage,
                              strokeWidth: 12,
                              backgroundColor: Theme.of(context).textTheme.bodyMedium!.color!.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(ringColor), // ✅ Dynamic ring color
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                value.toStringAsFixed(0),
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: ringColor),
                              ),
                              Text(unit, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 12, height: 12, decoration: BoxDecoration(color: ringColor, shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(status, style: TextStyle(color: ringColor, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      if (range != null) ...[
                        const SizedBox(height: 12),
                        Text("Optimal Range:", style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text("${minRange.toStringAsFixed(0)} - ${maxRange.toStringAsFixed(0)} $unit", style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ===== HISTORY SCREEN =====
class HistoryScreen extends StatefulWidget {
  final String? crop;
  const HistoryScreen({super.key, this.crop});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> dailyData = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDailyHistory();
  }

  Future<void> _fetchDailyHistory() async {
    try {
      final response = await ApiService.get(ApiService.dailyHistory);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map && data['items'] is List) {
          dailyData = (data['items'] as List).map((item) {
            final raw = item as Map<String, dynamic>;
            String displayDate = '—';
            if (raw.containsKey('date')) {
              final d = DateTime.tryParse(raw['date'].toString());
              if (d != null) {
                displayDate = '${_monthAbbrev(d.month)} ${d.day}';
              } else {
                final parts = raw['date'].toString().split('-');
                if (parts.length >= 3) {
                  displayDate = '${parts[1]}-${parts[2].split('T')[0]}';
                }
              }
            }
            return {
              'date': displayDate,
              'moisture': raw['avg_moisture'],
              'temperature': raw['avg_temperature'],
              'ph': raw['avg_ph'],
              'conductivity': raw['avg_ec'],
              'nitrogen': raw['avg_nitrogen'],
              'phosphorus': raw['avg_phosphorus'],
              'potassium': raw['avg_potassium'],
            };
          }).toList();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to load history: $e")));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _monthAbbrev(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  String _formatParamName(String key) {
    return key
        .split(RegExp(r'(?=[A-Z])'))
        .map((e) => e[0].toUpperCase() + e.substring(1))
        .join(' ')
        .replaceAll('Ph', 'pH')
        .replaceAll('Ec', 'EC');
  }

  String _formatValue(String key, dynamic value) {
    if (value is! num) return '—';
    if (key == 'ph' || key == 'temperature' || key == 'moisture') {
      return (value as num).toStringAsFixed(1);
    }
    return (value as num).toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final params = ['moisture', 'temperature', 'ph', 'conductivity', 'nitrogen', 'phosphorus', 'potassium'];
    return Scaffold(
      appBar: AppBar(
        title: const Text("7-Day Daily Averages"),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: dailyData.isEmpty
                  ? Center(child: Text("No daily data", style: Theme.of(context).textTheme.bodyMedium))
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: DataTable(
                          columns: [
                            const DataColumn(label: Text("Date")),
                            ...params.map((p) => DataColumn(label: Text(_formatParamName(p)))),
                          ],
                          rows: dailyData.map((day) {
                            return DataRow(cells: [
                              DataCell(Text(day['date'].toString())),
                              ...params.map((p) {
                                final val = day[p];
                                if (val == null) return const DataCell(Text("—"));
                                return DataCell(Text(_formatValue(p, val)));
                              }),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
            ),
    );
  }
}

// ===== SETTINGS SCREEN =====
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Appearance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              title: const Text("Dark Mode"),
              value: themeProvider.themeMode == ThemeMode.dark,
              onChanged: (value) {
                themeProvider.toggleTheme();
              },
              secondary: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
            ),
          ],
        ),
      ),
    );
  }
}