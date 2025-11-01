import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math' as math;
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/user_profile_service.dart';
import 'detailed_analytics_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  String get _weatherApiKey => dotenv.env['WEATHER_API_KEY'] ?? '';
  final String _city = "Davao";
  final String _countryCode = "PH";
  final UserProfileService _profileService = UserProfileService();
  bool _isLoadingWeather = false;
  bool _isLoadingForecast = false;
  Map<String, dynamic>? _weatherData;
  List<Map<String, dynamic>> _forecastData = [];
  String _dailyTip = "";
  int _solarEfficiency = 0;
  int _tipStreak = 0;
  int _longestStreak = 0;
  double _co2Saved = 0.0;
  DateTime? _streakStartDate;
  DateTime? _lastCheckInDate;
  Timer? _weatherTimer;
  bool _showSolarOutput = true;
  bool _showWeatherImpact = true;
  
  // Animation controller for graph
  late AnimationController _graphAnimationController;
  late Animation<double> _graphAnimation;
  bool _hasGraphAnimated = false;

  final List<String> _solarTips = [
    "Keep your panels clean for optimal energy production",
    "Run your washing machine during peak sunlight hours for max solar use",
    "Install your panels at a 15-degree angle for best results in tropical regions",
    "Monitor your energy usage to identify power-hungry appliances",
    "Use LED bulbs to reduce overall electricity consumption",
    "Regular maintenance checks can increase panel efficiency by up to 20%",
    "Consider battery storage to use solar power even at night",
    "Trim nearby trees to prevent shading on your solar panels",
    "Schedule heavy appliances like dryers during sunny afternoons",
    "Track weather forecasts to plan energy-intensive tasks on sunny days",
  ];

  @override
  void initState() {
    super.initState();
    
    // Initialize graph animation
    _graphAnimationController = AnimationController(
      duration: Duration(milliseconds: 3500), // Slowed down from 2000ms to 3500ms
      vsync: this,
    );
    _graphAnimation = CurvedAnimation(
      parent: _graphAnimationController,
      curve: Curves.easeInOutCubic,
    );
    
    _fetchWeatherData();
    _fetchForecastData();
    _loadDailyTip();
    _loadAchievements();
    _weatherTimer = Timer.periodic(Duration(minutes: 15), (timer) { 
      _fetchWeatherData();
      _fetchForecastData();
    });
  }

  @override
  void dispose() {
    _graphAnimationController.dispose();
    _weatherTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadDailyTip() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final savedDate = prefs.getString('tip_date');
    if (savedDate != today) {
      final random = math.Random();
      final newTip = _solarTips[random.nextInt(_solarTips.length)];
      await prefs.setString('tip_date', today);
      await prefs.setString('daily_tip', newTip);
      setState(() { _dailyTip = newTip; });
    } else {
      setState(() { _dailyTip = prefs.getString('daily_tip') ?? _solarTips[0]; });
    }
  }

  Future<void> _refreshDailyTip() async {
    final random = math.Random();
    final newTip = _solarTips[random.nextInt(_solarTips.length)];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('daily_tip', newTip);
    setState(() { _dailyTip = newTip; });
  }

  void _shareDailyTip() {
    if (_dailyTip.isNotEmpty) {
      // You can implement share functionality here using share_plus package
      // For now, we'll show a snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tip: $_dailyTip'),
          action: SnackBarAction(
            label: 'Copy',
            onPressed: () {
              // Copy to clipboard functionality can be added here
            },
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _loadAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _tipStreak = prefs.getInt('tip_streak') ?? 0;
      _co2Saved = prefs.getDouble('co2_saved') ?? 3.2;
    });
    
    // Automatically update streak on dashboard load
    try {
      final result = await _profileService.updateLoginStreak();
      final lastLoginDate = result['last_login_date'];
      final streakStartDate = result['streak_start_date'];
      final currentStreak = result['current_streak'] ?? 0;
      
      // Use streak start date directly from database
      DateTime? parsedStreakStartDate;
      DateTime? parsedLastCheckInDate;
      
      if (streakStartDate != null) {
        parsedStreakStartDate = DateTime.parse(streakStartDate);
      }
      
      if (lastLoginDate != null) {
        parsedLastCheckInDate = DateTime.parse(lastLoginDate);
      }
      
      setState(() {
        _tipStreak = currentStreak;
        _longestStreak = result['longest_streak'] ?? 0;
        _streakStartDate = parsedStreakStartDate;
        _lastCheckInDate = parsedLastCheckInDate;
      });
    } catch (e) {
      // If update fails, try to get the current streak
      final streakData = await _profileService.getLoginStreak();
      final lastLoginDate = streakData['last_login_date'];
      final streakStartDate = streakData['streak_start_date'];
      final currentStreak = streakData['current_streak'] ?? 0;
      
      // Use streak start date directly from database
      DateTime? parsedStreakStartDate;
      DateTime? parsedLastCheckInDate;
      
      if (streakStartDate != null) {
        parsedStreakStartDate = DateTime.parse(streakStartDate);
      }
      
      if (lastLoginDate != null) {
        parsedLastCheckInDate = DateTime.parse(lastLoginDate);
      }
      
      setState(() {
        _tipStreak = currentStreak;
        _longestStreak = streakData['longest_streak'] ?? 0;
        _streakStartDate = parsedStreakStartDate;
        _lastCheckInDate = parsedLastCheckInDate;
      });
    }
  }

  Future<void> _showCheckInDialog() async {
    final streakData = await _profileService.getLoginStreak();
    final currentStreak = streakData['current_streak'] ?? 0;
    final longestStreak = streakData['longest_streak'] ?? 0;
    final lastLoginDate = streakData['last_login_date'];
    final streakStartDate = streakData['streak_start_date'];
    
    // Use streak start date directly from database
    DateTime? parsedStreakStartDate;
    if (streakStartDate != null) {
      parsedStreakStartDate = DateTime.parse(streakStartDate);
    }
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4A90E2), Color(0xFF50C9C3)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today, size: 64, color: Colors.white),
                const SizedBox(height: 16),
                const Text('Daily Check-In', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 16),
                if (currentStreak > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(currentStreak.toString(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                                const Text('Current Streak', style: TextStyle(fontSize: 12, color: Colors.white70)),
                              ],
                            ),
                            Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
                            Column(
                              children: [
                                Text(longestStreak.toString(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                                const Text('Best Streak', style: TextStyle(fontSize: 12, color: Colors.white70)),
                              ],
                            ),
                          ],
                        ),
                        if (parsedStreakStartDate != null) ...[
                          const SizedBox(height: 12),
                          Divider(color: Colors.white.withOpacity(0.3)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.event, size: 16, color: Colors.white70),
                              const SizedBox(width: 8),
                              Text(
                                'Started: ${DateFormat('MMM d, yyyy').format(parsedStreakStartDate)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.access_time, size: 16, color: Colors.white70),
                              const SizedBox(width: 8),
                              Text(
                                'Last check-in: ${lastLoginDate != null ? DateFormat('MMM d, yyyy').format(DateTime.parse(lastLoginDate)) : 'N/A'}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(currentStreak == 0 ? 'Start your streak journey today!' : 'Keep your streak going!', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9))),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white70, fontSize: 16))),
                    ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _performCheckIn();
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF4A90E2), padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('Check In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _performCheckIn() async {
    try {
      final result = await _profileService.updateLoginStreak();
      final currentStreak = result['current_streak'] ?? 0;
      final isNewStreak = result['is_new_streak'] ?? false;
      final lastLoginDate = result['last_login_date'];
      final streakStartDate = result['streak_start_date'];
      
      // Use streak start date directly from database
      DateTime? parsedStreakStartDate;
      DateTime? parsedLastCheckInDate;
      
      if (streakStartDate != null) {
        parsedStreakStartDate = DateTime.parse(streakStartDate);
      }
      
      if (lastLoginDate != null) {
        parsedLastCheckInDate = DateTime.parse(lastLoginDate);
      }
      
      setState(() {
        _tipStreak = currentStreak;
        _longestStreak = result['longest_streak'] ?? 0;
        _streakStartDate = parsedStreakStartDate;
        _lastCheckInDate = parsedLastCheckInDate;
      });
      
      if (mounted) {
        final message = isNewStreak 
            ? '🔥 Amazing! $currentStreak day streak!' 
            : '✅ Already checked in today! Keep it up!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: const Color(0xFF4A90E2),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating streak: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _fetchWeatherData() async {
    if (_isLoadingWeather) return;
    setState(() { _isLoadingWeather = true; });
    try {
      final url = Uri.parse('https://api.openweathermap.org/data/2.5/weather?q=$_city,$_countryCode&appid=$_weatherApiKey&units=metric');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _weatherData = data;
          _solarEfficiency = _calculateSolarEfficiency(data);
          _isLoadingWeather = false;
        });
      } else {
        setState(() { _isLoadingWeather = false; });
      }
    } catch (e) {
      setState(() { _isLoadingWeather = false; });
    }
  }

  Future<void> _fetchForecastData() async {
    if (_isLoadingForecast) return;
    setState(() { _isLoadingForecast = true; });
    try {
      final url = Uri.parse('https://api.openweathermap.org/data/2.5/forecast?q=$_city,$_countryCode&appid=$_weatherApiKey&units=metric');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> forecastList = data['list'];
        
        // Group by day and get one forecast per day (noon)
        Map<String, Map<String, dynamic>> dailyForecasts = {};
        for (var item in forecastList) {
          final DateTime date = DateTime.parse(item['dt_txt']);
          final String dateKey = DateFormat('yyyy-MM-dd').format(date);
          
          // Take the noon forecast (12:00) for each day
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
        
        // Convert to list and sort by date
        List<Map<String, dynamic>> forecasts = dailyForecasts.values.toList();
        forecasts.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
        
        // Take only next 5 days
        setState(() {
          _forecastData = forecasts.take(5).toList();
          _isLoadingForecast = false;
        });
      } else {
        setState(() { _isLoadingForecast = false; });
      }
    } catch (e) {
      print('Error fetching forecast: $e');
      setState(() { _isLoadingForecast = false; });
    }
  }

  int _calculateSolarEfficiency(Map<String, dynamic> weatherData) {
    final clouds = weatherData['clouds']['all'] ?? 0;
    final main = weatherData['weather'][0]['main'].toLowerCase();
    if (main.contains('clear')) return 95;
    else if (main.contains('cloud')) return (75 - (clouds ~/ 4)).toInt();
    else if (main.contains('rain')) return 40;
    else if (main.contains('storm')) return 25;
    return 85;
  }

  LinearGradient _getWeatherGradient() {
    if (_weatherData == null) {
      return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF4A90E2), Color(0xFF50C9C3)]);
    }
    final main = _weatherData!['weather'][0]['main'].toLowerCase();
    if (main.contains('clear')) return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)]);
    else if (main.contains('cloud')) return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF4A90E2), Color(0xFF50C9C3)]);
    else if (main.contains('rain')) return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0EA5E9), Color(0xFF06B6D4)]);
    else if (main.contains('storm')) return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF475569), Color(0xFF64748B)]);
    return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF4A90E2), Color(0xFF50C9C3)]);
  }

  IconData _getWeatherIcon() {
    if (_weatherData == null) return Icons.wb_sunny;
    final main = _weatherData!['weather'][0]['main'].toLowerCase();
    if (main.contains('clear')) return Icons.wb_sunny;
    if (main.contains('cloud')) return Icons.cloud;
    if (main.contains('rain')) return Icons.grain;
    if (main.contains('storm')) return Icons.thunderstorm;
    return Icons.wb_sunny;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Animated gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0F9FF),
                  Color(0xFFFFFFFF),
                  Color(0xFFF0FDFA),
                ],
              ),
            ),
          ),
          // Floating orbs for depth
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0xFF4A90E2).withOpacity(0.1),
                    Color(0xFF4A90E2).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -150,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0xFF50C9C3).withOpacity(0.08),
                    Color(0xFF50C9C3).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await _fetchWeatherData();
                await _fetchForecastData();
              },
              color: Color(0xFF50C9C3),
              backgroundColor: Colors.white,
              strokeWidth: 3,
              child: CustomScrollView(
                physics: BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: SizedBox(height: 20)),
                  _buildTodayInsightCard(),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        SizedBox(height: 24),
                        _buildWeatherSolarGraph(),
                        SizedBox(height: 24),
                        _buildDailyTipCard(),
                        SizedBox(height: 24),
                        _buildAchievementsCard(),
                        SizedBox(height: 40),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayInsightCard() {
    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: _getWeatherGradient(),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            // Deep shadow
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 30,
              offset: Offset(0, 10),
              spreadRadius: -5,
            ),
            // Colored glow based on weather gradient
            BoxShadow(
              color: _getWeatherGradient().colors.first.withOpacity(0.4),
              blurRadius: 40,
              offset: Offset(0, 8),
              spreadRadius: 2,
            ),
            // Outer halo
            BoxShadow(
              color: _getWeatherGradient().colors.last.withOpacity(0.2),
              blurRadius: 60,
              offset: Offset(0, 12),
              spreadRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Padding(
              padding: EdgeInsets.all(28),
              child: _weatherData == null 
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Column(
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: Duration(milliseconds: 1500),
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: 0.8 + (value * 0.2),
                                child: Opacity(
                                  opacity: value,
                                  child: child,
                                ),
                              );
                            },
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Loading weather data...',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title with icon
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.1),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.wb_sunny,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          "Today's Solar Insight",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    
                    // Weather and Temperature Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.location_on, color: Colors.white.withOpacity(0.9), size: 16),
                                  SizedBox(width: 6),
                                  Text(
                                    _city,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.95),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_weatherData!['main']['temp'].toInt()}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 64,
                                      fontWeight: FontWeight.w300,
                                      height: 1,
                                      letterSpacing: -2,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: 6),
                                    child: Text(
                                      '°C',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 28,
                                        fontWeight: FontWeight.w300,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                _weatherData!['weather'][0]['description']
                                    .toString()
                                    .toUpperCase(),
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: Duration(milliseconds: 800),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Transform.rotate(
                                angle: (1 - value) * 0.5,
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.2),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(_getWeatherIcon(), color: Colors.white, size: 52),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Divider
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0),
                            Colors.white.withOpacity(0.3),
                            Colors.white.withOpacity(0),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 24),
                    
                    // Solar Efficiency and Stats Row
                    Row(
                      children: [
                        // Solar Efficiency
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withOpacity(0.2),
                                  Colors.white.withOpacity(0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.1),
                                  blurRadius: 15,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.bolt, color: Colors.white, size: 24),
                                    Text(
                                      "$_solarEfficiency%",
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: _solarEfficiency / 100,
                                    backgroundColor: Colors.white.withOpacity(0.2),
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    minHeight: 6,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  "Solar Efficiency",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        SizedBox(width: 16),
                        
                        // CO2 Saved
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withOpacity(0.2),
                                  Colors.white.withOpacity(0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.1),
                                  blurRadius: 15,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.eco, color: Colors.white, size: 24),
                                SizedBox(height: 12),
                                Text(
                                  "${_co2Saved.toStringAsFixed(1)}",
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Text(
                                  "kg CO₂",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withOpacity(0.85),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Saved Today",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDailyTipCard() {
    // Determine icon based on tip content
    IconData getTipIcon() {
      final tip = _dailyTip.toLowerCase();
      if (tip.contains('clean') || tip.contains('maintenance')) {
        return Icons.cleaning_services;
      } else if (tip.contains('washing') || tip.contains('appliance') || tip.contains('dryer')) {
        return Icons.local_laundry_service;
      } else if (tip.contains('panel') || tip.contains('install')) {
        return Icons.solar_power;
      } else if (tip.contains('monitor') || tip.contains('track') || tip.contains('usage')) {
        return Icons.analytics;
      } else if (tip.contains('led') || tip.contains('bulb')) {
        return Icons.lightbulb_outline;
      } else if (tip.contains('battery') || tip.contains('storage')) {
        return Icons.battery_charging_full;
      } else if (tip.contains('tree') || tip.contains('shading')) {
        return Icons.park;
      } else if (tip.contains('weather') || tip.contains('forecast')) {
        return Icons.wb_sunny;
      } else {
        return Icons.tips_and_updates;
      }
    }

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Color(0xFF4A90E2).withOpacity(0.08), // Light blue from welcome page
            Color(0xFF50C9C3).withOpacity(0.08), // Light teal from welcome page
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          // Main shadow
          BoxShadow(
            color: Color(0xFF4A90E2).withOpacity(0.12),
            blurRadius: 20,
            offset: Offset(0, 6),
            spreadRadius: 1,
          ),
          // Blue glow
          BoxShadow(
            color: Color(0xFF4A90E2).withOpacity(0.08),
            blurRadius: 35,
            offset: Offset(0, 8),
            spreadRadius: 3,
          ),
          // Teal glow
          BoxShadow(
            color: Color(0xFF50C9C3).withOpacity(0.06),
            blurRadius: 50,
            offset: Offset(0, 12),
            spreadRadius: 5,
          ),
        ],
        border: Border.all(
          color: Color(0xFF4A90E2).withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF4A90E2),
                      Color(0xFF50C9C3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    // Blue glow
                    BoxShadow(
                      color: Color(0xFF4A90E2).withOpacity(0.4),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                      spreadRadius: 1,
                    ),
                    // Teal glow
                    BoxShadow(
                      color: Color(0xFF50C9C3).withOpacity(0.3),
                      blurRadius: 20,
                      offset: Offset(0, 6),
                      spreadRadius: 2,
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.lightbulb,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Daily Solar Tip',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF4A90E2),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(Icons.refresh, color: Color(0xFF4A90E2).withOpacity(0.6), size: 20),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
                onPressed: _refreshDailyTip,
              ),
              SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.share, color: Color(0xFF4A90E2).withOpacity(0.6), size: 20),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
                onPressed: _shareDailyTip,
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                getTipIcon(),
                color: Color(0xFF50C9C3),
                size: 24,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  _dailyTip.isEmpty ? "Loading tip..." : _dailyTip,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4A90E2),
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherSolarGraph() {
    // Trigger animation when graph is built
    if (!_hasGraphAnimated && _forecastData.isNotEmpty) {
      _hasGraphAnimated = true;
      Future.delayed(Duration(milliseconds: 800), () { // Slowed down from 300ms to 800ms
        if (mounted) {
          _graphAnimationController.forward();
        }
      });
    }
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF1E293B),
            Color(0xFF0F172A),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          // Deep shadow
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 25,
            offset: Offset(0, 8),
            spreadRadius: 1,
          ),
          // Dark blue glow
          BoxShadow(
            color: Color(0xFF1E293B).withOpacity(0.6),
            blurRadius: 40,
            offset: Offset(0, 10),
            spreadRadius: 3,
          ),
          // Outer dark halo
          BoxShadow(
            color: Color(0xFF0F172A).withOpacity(0.4),
            blurRadius: 60,
            offset: Offset(0, 15),
            spreadRadius: 5,
          ),
        ],
        border: Border.all(
          color: Color(0xFF334155).withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF06B6D4).withOpacity(0.5),
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  child: Icon(Icons.show_chart, color: Colors.white, size: 20),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weather & Solar Output',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '5-Day Forecast Analysis',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 28),
            
            // Graph
            _isLoadingForecast
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(
                        color: Color(0xFF06B6D4),
                        strokeWidth: 3,
                      ),
                    ),
                  )
                : _forecastData.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Text(
                            'No forecast data available',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        ),
                      )
                    : Container(
                        height: 240,
                        child: AnimatedBuilder(
                          animation: _graphAnimation,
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
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 26,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() < 0 || value.toInt() >= _forecastData.length) {
                                      return Text('');
                                    }
                                    final date = _forecastData[value.toInt()]['date'] as DateTime;
                                    return Padding(
                                      padding: EdgeInsets.only(top: 6),
                                      child: Text(
                                        DateFormat('EEE').format(date),
                                        style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 32,
                                  interval: 25,
                                  getTitlesWidget: (value, meta) {
                                    return Padding(
                                      padding: EdgeInsets.only(right: 4),
                                      child: Text(
                                        '${value.toInt()}%',
                                        style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 8,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(
                              show: false,
                            ),
                            minX: 0,
                            maxX: (_forecastData.length - 1).toDouble(),
                            minY: 0,
                            maxY: 100,
                            lineBarsData: [
                              // Solar Output Line
                              if (_showSolarOutput)
                                LineChartBarData(
                                  spots: _forecastData.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final forecast = entry.value;
                                    final solarOutput = _calculateSolarOutputFromForecast(forecast);
                                    
                                    // Animated reveal: show data points progressively
                                    final progress = _graphAnimation.value * (_forecastData.length);
                                    if (idx > progress) {
                                      return FlSpot(idx.toDouble(), 0);
                                    }
                                    
                                    // Smooth interpolation for the current animating point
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
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter: (spot, percent, barData, index) {
                                      return FlDotCirclePainter(
                                        radius: 5,
                                        color: Color(0xFF0F172A),
                                        strokeWidth: 2.5,
                                        strokeColor: Color(0xFFF59E0B),
                                      );
                                    },
                                  ),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFFF59E0B).withOpacity(0.25),
                                        Color(0xFFEF4444).withOpacity(0.05),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                  shadow: Shadow(
                                    color: Color(0xFFF59E0B).withOpacity(0.4),
                                    blurRadius: 8,
                                  ),
                                ),
                              // Weather Impact Line
                              if (_showWeatherImpact)
                                LineChartBarData(
                                  spots: _forecastData.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final forecast = entry.value;
                                    final cloudCoverage = (forecast['clouds'] ?? 0).toDouble();
                                    final weatherImpact = (100.0 - cloudCoverage).clamp(0.0, 100.0);
                                    
                                    // Animated reveal: show data points progressively
                                    final progress = _graphAnimation.value * (_forecastData.length);
                                    if (idx > progress) {
                                      return FlSpot(idx.toDouble(), 0);
                                    }
                                    
                                    // Smooth interpolation for the current animating point
                                    if (idx == progress.floor() && idx < _forecastData.length - 1) {
                                      final t = progress - progress.floor();
                                      return FlSpot(idx.toDouble(), weatherImpact * t);
                                    }
                                    
                                    return FlSpot(idx.toDouble(), weatherImpact);
                                  }).toList(),
                                  isCurved: true,
                                  curveSmoothness: 0.4,
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter: (spot, percent, barData, index) {
                                      return FlDotCirclePainter(
                                        radius: 5,
                                        color: Color(0xFF0F172A),
                                        strokeWidth: 2.5,
                                        strokeColor: Color(0xFF06B6D4),
                                      );
                                    },
                                  ),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF06B6D4).withOpacity(0.2),
                                        Color(0xFF3B82F6).withOpacity(0.05),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                  shadow: Shadow(
                                    color: Color(0xFF06B6D4).withOpacity(0.4),
                                    blurRadius: 8,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
            
            // Legend
            SizedBox(height: 20),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildLegendItem(
                    Color(0xFFF59E0B), 
                    'Solar Output %',
                    _showSolarOutput,
                    () {
                      setState(() {
                        _showSolarOutput = !_showSolarOutput;
                      });
                    },
                  ),
                  _buildLegendItem(
                    Color(0xFF06B6D4), 
                    'Weather Impact',
                    _showWeatherImpact,
                    () {
                      setState(() {
                        _showWeatherImpact = !_showWeatherImpact;
                      });
                    },
                  ),
                ],
              ),
            ),
            
            // View Details Button
            SizedBox(height: 18),
            Center(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: 1.0),
                  duration: Duration(milliseconds: 200),
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF06B6D4).withOpacity(0.3),
                          blurRadius: 20,
                          offset: Offset(0, 6),
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: Color(0xFF0891B2).withOpacity(0.2),
                          blurRadius: 30,
                          offset: Offset(0, 10),
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailedAnalyticsScreen(),
                          ),
                        );
                      },
                      icon: Icon(Icons.analytics, size: 18),
                      label: Text(
                        'View Detailed Analytics',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF06B6D4),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, bool isActive, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      splashColor: color.withOpacity(0.2),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: isActive 
              ? LinearGradient(
                  colors: [
                    color.withOpacity(0.15),
                    color.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? color : Color(0xFF334155),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                gradient: isActive 
                    ? LinearGradient(colors: [color, color.withOpacity(0.7)])
                    : null,
                color: isActive ? null : Color(0xFF334155),
                borderRadius: BorderRadius.circular(3),
                boxShadow: isActive ? [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ] : null,
              ),
            ),
            SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isActive ? Colors.white : Color(0xFF64748B),
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateSolarOutputFromForecast(Map<String, dynamic> forecast) {
    final String weather = forecast['weather'].toString().toLowerCase();
    final int clouds = forecast['clouds'] ?? 0;
    
    // Calculate solar output based on weather conditions
    if (weather.contains('clear')) {
      return 95.0;
    } else if (weather.contains('clouds')) {
      // Partially cloudy - reduce based on cloud coverage
      return (85.0 - (clouds * 0.5)).clamp(40.0, 85.0);
    } else if (weather.contains('rain')) {
      return 30.0;
    } else if (weather.contains('storm') || weather.contains('thunder')) {
      return 20.0;
    } else {
      return 70.0;
    }
  }

  Widget _buildAchievementsCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          // Main shadow
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: Offset(0, 10),
            spreadRadius: -3,
          ),
          // Golden glow for achievements
          BoxShadow(
            color: Color(0xFFF59E0B).withOpacity(0.08),
            blurRadius: 40,
            offset: Offset(0, 12),
            spreadRadius: 2,
          ),
          // Outer warm halo
          BoxShadow(
            color: Color(0xFFD97706).withOpacity(0.05),
            blurRadius: 60,
            offset: Offset(0, 15),
            spreadRadius: 5,
          ),
        ],
        border: Border.all(
          color: Color(0xFFF59E0B).withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      // Deep shadow
                      BoxShadow(
                        color: Color(0xFFF59E0B).withOpacity(0.5),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                        spreadRadius: 1,
                      ),
                      // Golden glow
                      BoxShadow(
                        color: Color(0xFFD97706).withOpacity(0.3),
                        blurRadius: 25,
                        offset: Offset(0, 8),
                        spreadRadius: 3,
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(Icons.emoji_events, color: Colors.white, size: 22),
                ),
                SizedBox(width: 14),
                Text(
                  "Your Achievements",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _showCheckInDialog,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, (1 - value) * 20),
                      child: Opacity(
                        opacity: value,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF6B6B), Color(0xFFEE5A6F)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFFF6B6B).withOpacity(0.5),
                          blurRadius: 25,
                          offset: Offset(0, 10),
                          spreadRadius: 1,
                        ),
                        BoxShadow(
                          color: Color(0xFFEE5A6F).withOpacity(0.3),
                          blurRadius: 40,
                          offset: Offset(0, 15),
                          spreadRadius: 3,
                        ),
                      ],
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.local_fire_department,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "$_tipStreak Day Streak",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            _tipStreak > 0
                                ? "Tap to check in today!"
                                : "Tap to start your streak!",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (_streakStartDate != null && _tipStreak > 0) ...[
                            SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(Icons.event, size: 14, color: Colors.white.withOpacity(0.8)),
                                SizedBox(width: 6),
                                Text(
                                  "Started: ${DateFormat('MMM d, yyyy').format(_streakStartDate!)}",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withOpacity(0.85),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.access_time, size: 14, color: Colors.white.withOpacity(0.8)),
                                SizedBox(width: 6),
                                Text(
                                  "Last: ${_lastCheckInDate != null ? DateFormat('MMM d, yyyy').format(_lastCheckInDate!) : 'N/A'}",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withOpacity(0.85),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (_longestStreak > 0 && _longestStreak != _tipStreak) ...[
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "Best: $_longestStreak days",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 24),
            _buildStreakAchievement(
              icon: Icons.local_fire_department,
              title: "Streak Champion",
              description: "Reach 7 day streak",
              isUnlocked: _longestStreak >= 7,
              gradient: [Color(0xFFFF6B6B), Color(0xFFEE5A6F)],
              targetDays: 7,
            ),
            SizedBox(height: 14),
            _buildStreakAchievement(
              icon: Icons.star,
              title: "Consistency King",
              description: "Reach 30 day streak",
              isUnlocked: _longestStreak >= 30,
              gradient: [Color(0xFFF59E0B), Color(0xFFD97706)],
              targetDays: 30,
            ),
            SizedBox(height: 14),
            _buildStreakAchievement(
              icon: Icons.military_tech,
              title: "Solar Dedication",
              description: "Reach 100 day streak",
              isUnlocked: _longestStreak >= 100,
              gradient: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
              targetDays: 100,
            ),
            SizedBox(height: 14),
            _buildStreakAchievement(
              icon: Icons.workspace_premium,
              title: "Legend Status",
              description: "Reach 365 day streak",
              isUnlocked: _longestStreak >= 365,
              gradient: [Color(0xFF4A90E2), Color(0xFF50C9C3)],
              targetDays: 365,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakAchievement({
    required IconData icon,
    required String title,
    required String description,
    required bool isUnlocked,
    required List<Color> gradient,
    required int targetDays,
  }) {
    final progress = _longestStreak / targetDays;
    final progressPercent = (progress * 100).clamp(0, 100).toInt();
    
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: isUnlocked
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient,
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
              ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isUnlocked ? [
          // Main shadow for unlocked
          BoxShadow(
            color: gradient.first.withOpacity(0.25),
            blurRadius: 20,
            offset: Offset(0, 6),
            spreadRadius: 1,
          ),
          // Colored glow
          BoxShadow(
            color: gradient.last.withOpacity(0.15),
            blurRadius: 30,
            offset: Offset(0, 8),
            spreadRadius: 3,
          ),
        ] : [
          // Subtle shadow for locked
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isUnlocked
              ? Colors.white.withOpacity(0.3)
              : Color(0xFFCBD5E1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUnlocked 
                  ? Colors.white.withOpacity(0.2)
                  : Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isUnlocked 
                    ? Colors.white.withOpacity(0.3)
                    : Color(0xFFCBD5E1),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: isUnlocked ? Colors.white : Color(0xFF64748B),
              size: 26,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isUnlocked ? Colors.white : Color(0xFF475569),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    if (isUnlocked)
                      Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: isUnlocked
                        ? Colors.white.withOpacity(0.9)
                        : Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (!isUnlocked) ...[
                  SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      backgroundColor: Color(0xFFCBD5E1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF64748B),
                      ),
                      minHeight: 6,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "$progressPercent% ($_longestStreak/$targetDays days)",
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}