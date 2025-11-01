import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/planner_service.dart';

class DetailedAnalyticsScreen extends StatefulWidget {
  const DetailedAnalyticsScreen({Key? key}) : super(key: key);

  @override
  _DetailedAnalyticsScreenState createState() => _DetailedAnalyticsScreenState();
}

class _DetailedAnalyticsScreenState extends State<DetailedAnalyticsScreen> with TickerProviderStateMixin {
  String get _weatherApiKey => dotenv.env['WEATHER_API_KEY'] ?? '';
  final String _city = "Davao";
  final String _countryCode = "PH";
  final PlannerService _plannerService = PlannerService();
  
  bool _isLoadingForecast = false;
  List<Map<String, dynamic>> _forecastData = [];
  List<Map<String, dynamic>> _scheduledTasks = [];
  DateTime _selectedTaskDate = DateTime.now();
  
  // Animation controllers
  late AnimationController _solarAnimationController;
  late AnimationController _tempAnimationController;
  late AnimationController _taskAnimationController;
  late AnimationController _energyAnimationController;
  
  late Animation<double> _solarAnimation;
  late Animation<double> _tempAnimation;
  late Animation<double> _taskAnimation;
  late Animation<double> _energyAnimation;
  
  bool _hasTaskAnimated = false;
  bool _hasEnergyAnimated = false;
  
  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _solarAnimationController = AnimationController(
      duration: Duration(milliseconds: 4000), // Slower for detailed view
      vsync: this,
    );
    _solarAnimation = CurvedAnimation(
      parent: _solarAnimationController,
      curve: Curves.easeInOutCubic,
    );
    
    _tempAnimationController = AnimationController(
      duration: Duration(milliseconds: 4000),
      vsync: this,
    );
    _tempAnimation = CurvedAnimation(
      parent: _tempAnimationController,
      curve: Curves.easeInOutCubic,
    );
    
    _taskAnimationController = AnimationController(
      duration: Duration(milliseconds: 4500), // Even slower for pie chart
      vsync: this,
    );
    _taskAnimation = CurvedAnimation(
      parent: _taskAnimationController,
      curve: Curves.easeInOutCubic,
    );
    
    _energyAnimationController = AnimationController(
      duration: Duration(milliseconds: 4000),
      vsync: this,
    );
    _energyAnimation = CurvedAnimation(
      parent: _energyAnimationController,
      curve: Curves.easeInOutCubic,
    );
    
    // Start solar and temp animations immediately (on page load)
    Future.delayed(Duration(milliseconds: 500), () {
      if (mounted) {
        _solarAnimationController.forward();
      }
    });
    
    Future.delayed(Duration(milliseconds: 700), () {
      if (mounted) {
        _tempAnimationController.forward();
      }
    });
    
    _fetchForecastData();
    _loadScheduledTasks();
  }

  @override
  void dispose() {
    _solarAnimationController.dispose();
    _tempAnimationController.dispose();
    _taskAnimationController.dispose();
    _energyAnimationController.dispose();
    super.dispose();
  }

  Future<void> _fetchForecastData() async {
    setState(() { _isLoadingForecast = true; });
    try {
      final url = Uri.parse('https://api.openweathermap.org/data/2.5/forecast?q=$_city,$_countryCode&appid=$_weatherApiKey&units=metric');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> forecastList = data['list'];
        
        Map<String, Map<String, dynamic>> dailyForecasts = {};
        for (var item in forecastList) {
          final DateTime date = DateTime.parse(item['dt_txt']);
          final String dateKey = DateFormat('yyyy-MM-dd').format(date);
          
          if (date.hour == 12 || !dailyForecasts.containsKey(dateKey)) {
            dailyForecasts[dateKey] = {
              'date': date,
              'temp': item['main']['temp'].toDouble(),
              'clouds': item['clouds']['all'],
              'weather': item['weather'][0]['main'],
              'description': item['weather'][0]['description'],
            };
          }
        }
        
        List<Map<String, dynamic>> forecasts = dailyForecasts.values.toList();
        forecasts.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
        
        setState(() {
          _forecastData = forecasts.take(7).toList();
          _isLoadingForecast = false;
        });
      }
    } catch (e) {
      setState(() { _isLoadingForecast = false; });
    }
  }

  Future<void> _loadScheduledTasks() async {
    try {
      final tasks = await _plannerService.getTasksByDate(_selectedTaskDate);
      setState(() {
        _scheduledTasks = tasks.where((task) => 
          task['scheduled_date'] != null && 
          task['is_completed'] != true
        ).toList();
      });
    } catch (e) {
      print('Error loading tasks: $e');
    }
  }

  void _changeTaskDate(int days) {
    setState(() {
      _selectedTaskDate = _selectedTaskDate.add(Duration(days: days));
    });
    _loadScheduledTasks();
  }

  Future<void> _pickTaskDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedTaskDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Color(0xFF8B5CF6),
              onPrimary: Colors.white,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: Color(0xFF0F172A),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTaskDate) {
      setState(() {
        _selectedTaskDate = picked;
      });
      _loadScheduledTasks();
    }
  }

  double _calculateSolarOutputFromForecast(Map<String, dynamic> forecast) {
    final String weather = forecast['weather'].toString().toLowerCase();
    final int clouds = forecast['clouds'] ?? 0;
    
    if (weather.contains('clear')) {
      return 95.0;
    } else if (weather.contains('clouds')) {
      return (85.0 - (clouds * 0.5)).clamp(40.0, 85.0);
    } else if (weather.contains('rain')) {
      return 30.0;
    } else if (weather.contains('storm') || weather.contains('thunder')) {
      return 20.0;
    } else {
      return 70.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detailed Graph Analytics',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _fetchForecastData();
            await _loadScheduledTasks();
          },
          color: Color(0xFF06B6D4),
          backgroundColor: Color(0xFF1E293B),
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWeatherSolarGraph(),
                SizedBox(height: 24),
                _buildTemperatureTrendGraph(),
                SizedBox(height: 24),
                _buildTaskScheduleGraph(),
                SizedBox(height: 24),
                _buildEnergyProductionGraph(),
                SizedBox(height: 24),
                _buildTaskEnergyOptimizationCard(),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherSolarGraph() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFF59E0B).withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0xFFEF4444).withOpacity(0.2),
            blurRadius: 40,
            spreadRadius: 5,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF06B6D4).withOpacity(0.5),
                        blurRadius: 16,
                      )
                    ],
                  ),
                  child: Icon(Icons.wb_sunny, color: Colors.white, size: 20),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Solar Output Forecast',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '7-Day Extended Forecast',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 28),
            _isLoadingForecast
                ? Center(
                    child: CircularProgressIndicator(color: Color(0xFF06B6D4)),
                  )
                : Container(
                    height: 260,
                    child: AnimatedBuilder(
                      animation: _solarAnimation,
                      builder: (context, child) {
                        return LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: 25,
                              getDrawingHorizontalLine: (value) {
                                return FlLine(
                                  color: Color(0xFF334155).withOpacity(0.3),
                                  strokeWidth: 0.5,
                                  dashArray: [5, 5],
                                );
                              },
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() < 0 || value.toInt() >= _forecastData.length) {
                                  return Text('');
                                }
                                final date = _forecastData[value.toInt()]['date'] as DateTime;
                                return Padding(
                                  padding: EdgeInsets.only(top: 8),
                                  child: Text(
                                    DateFormat('EEE').format(date),
                                    style: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 38,
                              interval: 25,
                              getTitlesWidget: (value, meta) {
                                return Padding(
                                  padding: EdgeInsets.only(right: 6),
                                  child: Text(
                                    '${value.toInt()}%',
                                    style: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 9,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: (_forecastData.length - 1).toDouble(),
                        minY: 0,
                        maxY: 100,
                        lineBarsData: [
                          LineChartBarData(
                            spots: _forecastData.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final forecast = entry.value;
                              final solarOutput = _calculateSolarOutputFromForecast(forecast);
                              
                              // Animated reveal
                              final progress = _solarAnimation.value * (_forecastData.length);
                              if (idx > progress) {
                                return FlSpot(idx.toDouble(), 0);
                              }
                              
                              // Smooth interpolation
                              if (idx == progress.floor() && idx < _forecastData.length - 1) {
                                final t = progress - progress.floor();
                                return FlSpot(idx.toDouble(), solarOutput * t);
                              }
                              
                              return FlSpot(idx.toDouble(), solarOutput);
                            }).toList(),
                            isCurved: true,
                            curveSmoothness: 0.4,
                            gradient: LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                            ),
                            barWidth: 4,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 6,
                                  color: Color(0xFFF59E0B),
                                  strokeWidth: 3,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFFF59E0B).withOpacity(0.4),
                                  Color(0xFFEF4444).withOpacity(0.1),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            shadow: Shadow(
                              color: Color(0xFFF59E0B).withOpacity(0.8),
                              blurRadius: 20,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemperatureTrendGraph() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFEF4444).withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0xFFF59E0B).withOpacity(0.2),
            blurRadius: 40,
            spreadRadius: 5,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFEF4444).withOpacity(0.5),
                        blurRadius: 16,
                      )
                    ],
                  ),
                  child: Icon(Icons.thermostat, color: Colors.white, size: 20),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Temperature Trends',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Panel efficiency vs temperature',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 28),
            Container(
              height: 220,
              child: AnimatedBuilder(
                animation: _tempAnimation,
                builder: (context, child) {
                  return LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 10,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Color(0xFF334155).withOpacity(0.3),
                        strokeWidth: 0.5,
                        dashArray: [5, 5],
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < 0 || value.toInt() >= _forecastData.length) {
                            return Text('');
                          }
                          final date = _forecastData[value.toInt()]['date'] as DateTime;
                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('EEE').format(date),
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 10,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        interval: 10,
                        getTitlesWidget: (value, meta) {
                          return Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Text(
                              '${value.toInt()}°',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 9,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (_forecastData.length - 1).toDouble(),
                  minY: 20,
                  maxY: 40,
                  lineBarsData: [
                    LineChartBarData(
                      spots: _forecastData.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final forecast = entry.value;
                        final temp = forecast['temp'] ?? 28.0;
                        
                        // Animated reveal
                        final progress = _tempAnimation.value * (_forecastData.length);
                        if (idx > progress) {
                          return FlSpot(idx.toDouble(), 20);
                        }
                        
                        // Smooth interpolation
                        if (idx == progress.floor() && idx < _forecastData.length - 1) {
                          final t = progress - progress.floor();
                          final baseTemp = 20.0;
                          return FlSpot(idx.toDouble(), baseTemp + (temp - baseTemp) * t);
                        }
                        
                        return FlSpot(idx.toDouble(), temp);
                      }).toList(),
                      isCurved: true,
                      curveSmoothness: 0.4,
                      gradient: LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFF59E0B)],
                      ),
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 6,
                            color: Color(0xFFEF4444),
                            strokeWidth: 3,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFEF4444).withOpacity(0.4),
                            Color(0xFFF59E0B).withOpacity(0.1),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      shadow: Shadow(
                        color: Color(0xFFEF4444).withOpacity(0.8),
                        blurRadius: 20,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskScheduleGraph() {
    // Trigger task animation when this widget is built
    if (!_hasTaskAnimated && _scheduledTasks.isNotEmpty) {
      _hasTaskAnimated = true;
      Future.delayed(Duration(milliseconds: 1200), () {
        if (mounted) {
          _taskAnimationController.forward();
        }
      });
    }
    
    // Group tasks by appliance type - sum up duration hours
    Map<String, double> tasksByType = {};
    Map<String, Color> categoryColors = {
      'Washing Machine': Color(0xFFFF1493), // Hot Pink - Vibrant
      'TV': Color(0xFF9370DB), // Medium Purple
      'Air Conditioner': Color(0xFF00CED1), // Dark Turquoise
      'Refrigerator': Color(0xFF87CEEB), // Sky Blue
      'Electric Heater': Color(0xFFFF6347), // Tomato Red
      'Dishwasher': Color(0xFFBA55D3), // Medium Orchid
      'Water Heater': Color(0xFFFFD700), // Gold
      'Heater': Color(0xFFFF4500), // Orange Red
      'Dryer': Color(0xFFFFA500), // Orange
      'Microwave': Color(0xFF00FA9A), // Medium Spring Green
      'Other': Color(0xFF7B68EE), // Medium Slate Blue
    };

    for (var task in _scheduledTasks) {
      String type = task['appliance_type'] ?? 'Other';
      double duration = (task['duration_hours'] ?? 1.0).toDouble();
      tasksByType[type] = (tasksByType[type] ?? 0.0) + duration;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFBA55D3).withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0xFF00CED1).withOpacity(0.2),
            blurRadius: 40,
            spreadRadius: 5,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF8B5CF6).withOpacity(0.5),
                        blurRadius: 16,
                      )
                    ],
                  ),
                  child: Icon(Icons.pie_chart, color: Colors.white, size: 20),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Task Distribution',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'By total hours scheduled',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            // Date Selector
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Color(0xFF1E293B).withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Color(0xFF334155),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: () => _changeTaskDate(-1),
                    iconSize: 24,
                  ),
                  GestureDetector(
                    onTap: _pickTaskDate,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF8B5CF6).withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Text(
                            DateFormat('MMM dd, yyyy').format(_selectedTaskDate),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, color: Colors.white),
                    onPressed: () => _changeTaskDate(1),
                    iconSize: 24,
                  ),
                ],
              ),
            ),
            SizedBox(height: 28),
            _scheduledTasks.isEmpty
                ? Container(
                    height: 300,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 48,
                            color: Color(0xFF64748B),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No tasks scheduled yet',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final isSmallScreen = constraints.maxWidth < 500;
                      
                      if (isSmallScreen) {
                        // Column layout for small screens - chart above, legend below
                        return Column(
                          children: [
                            // Pie Chart
                            Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFBA55D3).withOpacity(0.3),
                                    blurRadius: 40,
                                    spreadRadius: 8,
                                  ),
                                  BoxShadow(
                                    color: Color(0xFF00CED1).withOpacity(0.25),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                  BoxShadow(
                                    color: Color(0xFFFF1493).withOpacity(0.15),
                                    blurRadius: 20,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                              child: AnimatedBuilder(
                                animation: _taskAnimation,
                                builder: (context, child) {
                                  return PieChart(
                                    PieChartData(
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 45,
                                      sections: tasksByType.entries.map((entry) {
                                        final total = tasksByType.values.reduce((a, b) => a + b);
                                        final percentage = (entry.value / total * 100);
                                        final baseColor = categoryColors[entry.key] ?? Color(0xFF64748B);
                                        
                                        // Animated pie chart - sweep in effect
                                        final animatedValue = entry.value * _taskAnimation.value;
                                        
                                        return PieChartSectionData(
                                          color: baseColor,
                                          value: animatedValue,
                                          title: _taskAnimation.value > 0.8 ? '${percentage.toStringAsFixed(0)}%' : '',
                                          radius: 65,
                                      titleStyle: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withOpacity(0.8),
                                            blurRadius: 6,
                                            offset: Offset(2, 2),
                                          ),
                                          Shadow(
                                            color: baseColor.withOpacity(0.9),
                                            blurRadius: 15,
                                            offset: Offset(0, 0),
                                          ),
                                          Shadow(
                                            color: Colors.white.withOpacity(0.4),
                                            blurRadius: 3,
                                            offset: Offset(0, 0),
                                          ),
                                        ],
                                      ),
                                      borderSide: BorderSide(
                                        color: Colors.white.withOpacity(0.25),
                                        width: 2,
                                      ),
                                      badgeWidget: null,
                                    );
                                  }).toList(),
                                  pieTouchData: PieTouchData(
                                    enabled: true,
                                    touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                                  ),
                                ),
                              );
                                },
                              ),
                            ),
                            SizedBox(height: 20),
                            // Legend below - horizontal wrap
                            Wrap(
                              spacing: 16,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: tasksByType.entries.map((entry) {
                                final color = categoryColors[entry.key] ?? Color(0xFF64748B);
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            color,
                                            color.withOpacity(0.6),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(3),
                                        boxShadow: [
                                          BoxShadow(
                                            color: color.withOpacity(0.5),
                                            blurRadius: 6,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.4),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      entry.key,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      '${entry.value.toStringAsFixed(1)}h',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ],
                        );
                      }
                      
                      // Original Row layout for larger screens
                      return Container(
                        height: 300,
                        child: Row(
                          children: [
                            // Pie Chart
                            Expanded(
                              flex: 3,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    // Outer glow - purple
                                    BoxShadow(
                                      color: Color(0xFFBA55D3).withOpacity(0.3),
                                      blurRadius: 50,
                                      spreadRadius: 10,
                                    ),
                                    // Mid glow - cyan
                                    BoxShadow(
                                      color: Color(0xFF00CED1).withOpacity(0.25),
                                      blurRadius: 35,
                                      spreadRadius: 6,
                                    ),
                                    // Inner glow - pink
                                    BoxShadow(
                                      color: Color(0xFFFF1493).withOpacity(0.15),
                                      blurRadius: 25,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: AnimatedBuilder(
                                  animation: _taskAnimation,
                                  builder: (context, child) {
                                    return PieChart(
                                      PieChartData(
                                        sectionsSpace: 3,
                                        centerSpaceRadius: 50,
                                        sections: tasksByType.entries.map((entry) {
                                          final total = tasksByType.values.reduce((a, b) => a + b);
                                          final percentage = (entry.value / total * 100);
                                          final baseColor = categoryColors[entry.key] ?? Color(0xFF64748B);
                                      
                                          // Animated pie chart - sweep in effect
                                          final animatedValue = entry.value * _taskAnimation.value;
                                      
                                          return PieChartSectionData(
                                            color: baseColor,
                                            value: animatedValue,
                                            title: _taskAnimation.value > 0.8 ? '${percentage.toStringAsFixed(0)}%' : '',
                                            radius: 85,
                                    titleStyle: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      shadows: [
                                        // Deep shadow for depth
                                        Shadow(
                                          color: Colors.black.withOpacity(0.8),
                                          blurRadius: 6,
                                          offset: Offset(2, 2),
                                        ),
                                        // Colored glow matching section
                                        Shadow(
                                          color: baseColor.withOpacity(0.9),
                                          blurRadius: 15,
                                          offset: Offset(0, 0),
                                        ),
                                        // Extra bright center glow
                                        Shadow(
                                          color: Colors.white.withOpacity(0.4),
                                          blurRadius: 3,
                                          offset: Offset(0, 0),
                                        ),
                                      ],
                                    ),
                                    borderSide: BorderSide(
                                      color: Colors.white.withOpacity(0.25),
                                      width: 2,
                                    ),
                                    badgeWidget: null,
                                  );
                                }).toList(),
                                pieTouchData: PieTouchData(
                                  enabled: true,
                                  touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                                ),
                              ),
                            );
                                  },
                                ),
                              ),
                            ),
                        SizedBox(width: 40),
                        // Legend
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: EdgeInsets.only(left: 16),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: tasksByType.entries.map((entry) {
                                final color = categoryColors[entry.key] ?? Color(0xFF64748B);
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              color,
                                              color.withOpacity(0.6),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(5),
                                          boxShadow: [
                                            // Intense inner glow
                                            BoxShadow(
                                              color: color.withOpacity(0.7),
                                              blurRadius: 10,
                                              spreadRadius: 1.5,
                                            ),
                                            // Outer glow
                                            BoxShadow(
                                              color: color.withOpacity(0.4),
                                              blurRadius: 20,
                                              spreadRadius: 3,
                                            ),
                                            // Soft outer halo
                                            BoxShadow(
                                              color: color.withOpacity(0.25),
                                              blurRadius: 30,
                                              spreadRadius: 5,
                                            ),
                                          ],
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.4),
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              entry.key,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              '${entry.value.toStringAsFixed(1)} hrs',
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnergyProductionGraph() {
    // Trigger energy production animation when widget builds (scroll into view)
    if (!_hasEnergyAnimated) {
      _hasEnergyAnimated = true;
      Future.delayed(Duration(milliseconds: 1200), () {
        if (mounted) {
          _energyAnimationController.forward();
        }
      });
    }
    
    // Simulated energy production data
    List<double> energyData = [3.2, 4.1, 3.8, 4.5, 3.9, 4.2, 3.7];
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF10B981).withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0xFF34D399).withOpacity(0.2),
            blurRadius: 40,
            spreadRadius: 5,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF10B981).withOpacity(0.5),
                        blurRadius: 16,
                      )
                    ],
                  ),
                  child: Icon(Icons.bolt, color: Colors.white, size: 20),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Energy Production',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Daily kWh generation',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 28),
            Container(
              height: 220,
              child: AnimatedBuilder(
                animation: _energyAnimation,
                builder: (context, child) {
                  return BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 5,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          tooltipBgColor: Color(0xFF1E293B),
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${rod.toY.toStringAsFixed(1)} kWh',
                          TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < 0 || value.toInt() >= _forecastData.length) {
                            return Text('');
                          }
                          final date = _forecastData[value.toInt()]['date'] as DateTime;
                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('EEE').format(date),
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 10,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          return Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Text(
                              '${value.toInt()}kW',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 9,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Color(0xFF334155).withOpacity(0.3),
                        strokeWidth: 0.5,
                        dashArray: [5, 5],
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: energyData.asMap().entries.map((entry) {
                    // Animated bar growth - grow from 0 to full height
                    final animatedValue = entry.value * _energyAnimation.value;
                    
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: animatedValue,
                          gradient: LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF34D399)],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          width: 28,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: 5,
                            color: Color(0xFF334155).withOpacity(0.2),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskEnergyOptimizationCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Color(0xFF06B6D4).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 8),
          )
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Color(0xFFFBBF24), size: 24),
                SizedBox(width: 12),
                Text(
                  'Task Optimization Tips',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            _buildOptimizationTip(
              Icons.wb_sunny,
              'Best Time for High-Energy Tasks',
              'Schedule between 10 AM - 2 PM for maximum solar output',
              Color(0xFFF59E0B),
            ),
            SizedBox(height: 16),
            _buildOptimizationTip(
              Icons.battery_charging_full,
              'Energy Storage',
              'Store excess energy during peak hours for evening use',
              Color(0xFF10B981),
            ),
            SizedBox(height: 16),
            _buildOptimizationTip(
              Icons.cloud,
              'Weather-Based Planning',
              'Postpone energy-intensive tasks on cloudy days',
              Color(0xFF06B6D4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptimizationTip(IconData icon, String title, String description, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
