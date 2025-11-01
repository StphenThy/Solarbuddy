import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:weather_icons/weather_icons.dart'; // ✅ added
import 'hourly_forecast_screen.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({Key? key}) : super(key: key);

  @override
  _ForecastScreenState createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Map<String, dynamic>? _currentWeather;
  List<dynamic>? _dailyForecast;
  bool _isLoading = true;

  String get _weatherApiKey => dotenv.env['WEATHER_API_KEY'] ?? '';
  final String _city = "Davao";
  final String _countryCode = "PH";

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 900),
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.forward();
      _fetchWeatherData();
      Timer.periodic(Duration(minutes: 15), (_) => _fetchWeatherData());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetchWeatherData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 🌤️ Fetch current weather
      final currentResponse = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$_city,$_countryCode&appid=$_weatherApiKey&units=metric',
        ),
      );

      if (currentResponse.statusCode != 200) {
        throw Exception('Failed to load current weather');
      }

      final currentData = jsonDecode(currentResponse.body);

      // 📅 Fetch 5-day forecast
      final forecastResponse = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/forecast?q=$_city,$_countryCode&appid=$_weatherApiKey&units=metric',
        ),
      );

      if (forecastResponse.statusCode != 200) {
        throw Exception('Failed to load forecast');
      }

      final forecastData = jsonDecode(forecastResponse.body);

      // Group forecast by day
      Map<String, List<dynamic>> dailyGroups = {};
      for (var item in forecastData['list']) {
        String date = item['dt_txt'].split(' ')[0];
        dailyGroups.putIfAbsent(date, () => []).add(item);
      }

      List<dynamic> dailyForecast = [];
      dailyGroups.forEach((date, items) {
        double maxTemp = items.map((i) => i['main']['temp'] as double).reduce(math.max);
        double minTemp = items.map((i) => i['main']['temp'] as double).reduce(math.min);
        String icon = items.first['weather'][0]['icon'];
        String condition = items.first['weather'][0]['main'];

        dailyForecast.add({
          'date': date,
          'temp_max': maxTemp,
          'temp_min': minTemp,
          'icon': icon,
          'condition': condition,
          'hourly_data': items,
        });
        
        // Debug log
        print('📅 $date: Min: $minTemp°C, Max: $maxTemp°C, Condition: $condition');
      });

      if (mounted) {
        setState(() {
          _currentWeather = currentData;
          _dailyForecast = dailyForecast.take(10).toList();
          _isLoading = false;
          // ✅ DEBUG: Log current temp
          print('✅ Updated current temp: ${_currentWeather?['main']['temp']}°C at ${DateTime.now()}');
        });
      }
    } catch (e) {
      print('❌ Error fetching weather: $e'); // ✅ DEBUG LOG
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ✅ Only changed icons here
  IconData _getWeatherIcon(String iconCode) {
    if (iconCode.startsWith('01')) {
      return iconCode.endsWith('d')
          ? WeatherIcons.day_sunny
          : WeatherIcons.night_clear;
    }
    if (iconCode.startsWith('02')) {
      return iconCode.endsWith('d')
          ? WeatherIcons.day_cloudy
          : WeatherIcons.night_alt_cloudy;
    }
    if (iconCode.startsWith('03')) return WeatherIcons.cloud;
    if (iconCode.startsWith('04')) return WeatherIcons.cloudy;
    if (iconCode.startsWith('09')) return WeatherIcons.showers;
    if (iconCode.startsWith('10')) {
      return iconCode.endsWith('d')
          ? WeatherIcons.day_rain
          : WeatherIcons.night_alt_rain;
    }
    if (iconCode.startsWith('11')) return WeatherIcons.thunderstorm;
    if (iconCode.startsWith('50')) return WeatherIcons.fog;
    return WeatherIcons.na;
  }

  // Get hourly data for today and tomorrow
  Future<List<dynamic>> _getHourlyData() async {
    if (_dailyForecast == null || _dailyForecast!.isEmpty) return [];

    // Get today's hourly data
    final today = _dailyForecast![0]['hourly_data'] as List<dynamic>;

    // Also get tomorrow's data if needed
    if (_dailyForecast!.length > 1) {
      final tomorrow = _dailyForecast![1]['hourly_data'] as List<dynamic>;
      today.addAll(tomorrow);
    }

    return today;
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF4A90E2),
              Color(0xFF50C9C3),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: RefreshIndicator(
          onRefresh: () async {
            await _fetchWeatherData();
          },
          color: Colors.white,
          child: SafeArea(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 10),

                          // Modern Header with Location
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.location_on_rounded, 
                                        color: Colors.white.withOpacity(0.9), 
                                        size: 20
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        "$_city",
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    DateFormat('EEEE, MMM d').format(DateTime.now()),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.8),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.wb_sunny_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 30),

                          // Current Weather Card - Glassmorphism
                          Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.25),
                                  Colors.white.withOpacity(0.15),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Weather Icon & Temperature
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _currentWeather?['weather']?.first?['description']
                                                    ?.toString()
                                                    .split(' ')
                                                    .map((word) => word[0].toUpperCase() + word.substring(1))
                                                    .join(' ') ??
                                                'Loading...',
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.white.withOpacity(0.9),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "${_currentWeather?['main']?['temp']?.round() ?? '--'}",
                                                style: TextStyle(
                                                  fontSize: 64,
                                                  fontWeight: FontWeight.w300,
                                                  color: Colors.white,
                                                  height: 1,
                                                ),
                                              ),
                                              Text(
                                                "°C",
                                                style: TextStyle(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w300,
                                                  color: Colors.white.withOpacity(0.8),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 100,
                                      height: 100,
                                      child: AnimatedWeatherDisplay(
                                        iconCode: _currentWeather?['weather']?.first?['icon'],
                                        animation: _controller,
                                      ),
                                    ),
                                  ],
                                ),
                                
                                SizedBox(height: 20),
                                
                                Divider(color: Colors.white.withOpacity(0.3), thickness: 1),
                                
                                SizedBox(height: 20),
                                
                                // Weather Details Grid
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildWeatherDetail(
                                      Icons.water_drop_rounded,
                                      'Humidity',
                                      '${_currentWeather?['main']?['humidity'] ?? '--'}%',
                                    ),
                                    Container(
                                      height: 40,
                                      width: 1,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                    _buildWeatherDetail(
                                      Icons.air_rounded,
                                      'Wind',
                                      '${_currentWeather?['wind']?['speed'] ?? '--'} m/s',
                                    ),
                                    Container(
                                      height: 40,
                                      width: 1,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                    _buildWeatherDetail(
                                      Icons.thermostat_rounded,
                                      'Feels Like',
                                      '${_currentWeather?['main']?['feels_like']?.round() ?? '--'}°',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 24),

                          // Hourly Forecast Title
                          Text(
                            'Today',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),

                          SizedBox(height: 16),

                          // Hourly Forecast - Horizontal Scroll
                          FutureBuilder<List<dynamic>>(
                            future: _getHourlyData(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                );
                              }

                              final hourlyData = snapshot.data!;
                              final now = DateTime.now();
                              final displayData = hourlyData.where((item) {
                                final dt = DateTime.parse(item['dt_txt']);
                                return dt.isAfter(now);
                              }).take(12).toList();

                              if (displayData.isEmpty) {
                                return SizedBox.shrink();
                              }

                              return Container(
                                height: 140,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: displayData.length,
                                  itemBuilder: (context, i) {
                                    final item = displayData[i];
                                    final dt = DateTime.parse(item['dt_txt']);
                                    final tempValue = item['main']?['temp'];
                                    final temp = tempValue != null ? tempValue.round() : 0;
                                    final iconCode = item['weather']?[0]?['icon'] ?? '01d';
                                    final isNow = i == 0;

                                    return Container(
                                      width: 80,
                                      margin: EdgeInsets.only(right: 12),
                                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: isNow
                                              ? [
                                                  Colors.white.withOpacity(0.35),
                                                  Colors.white.withOpacity(0.25),
                                                ]
                                              : [
                                                  Colors.white.withOpacity(0.2),
                                                  Colors.white.withOpacity(0.1),
                                                ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(isNow ? 0.4 : 0.2),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            isNow ? 'Now' : DateFormat('HH:mm').format(dt),
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: isNow ? FontWeight.w600 : FontWeight.w500,
                                              color: Colors.white.withOpacity(0.9),
                                            ),
                                          ),
                                          Icon(
                                            _getWeatherIcon(iconCode),
                                            color: Colors.white,
                                            size: 32,
                                          ),
                                          Text(
                                            '$temp°',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),

                          SizedBox(height: 28),

                          // 5-Day Forecast Title
                          Text(
                            '5-Day Forecast',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),

                          SizedBox(height: 16),

                          // Daily Forecast Cards
                          if (_dailyForecast != null)
                            ..._dailyForecast!.take(5).toList().asMap().entries.map((entry) {
                              final index = entry.key;
                              final day = entry.value;
                              final date = DateTime.parse(day['date'] ?? DateTime.now().toIso8601String());
                              final isToday = date.day == DateTime.now().day;

                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => HourlyForecastScreen(
                                        day: day,
                                        dailyForecast: _dailyForecast!,
                                        currentIndex: index,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: EdgeInsets.only(bottom: 12),
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withOpacity(0.2),
                                        Colors.white.withOpacity(0.1),
                                      ],
                                      begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        isToday ? 'Today' : DateFormat('EEEE').format(date),
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            _getWeatherIcon(day['icon'] ?? '01d'),
                                            color: Colors.white.withOpacity(0.9),
                                            size: 24,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            day['condition'] ?? 'Clear',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.white.withOpacity(0.8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            '${day['temp_min']?.round() ?? '--'}°',
                                            style: TextStyle(
                                              fontSize: 15,
                                              color: Colors.white.withOpacity(0.7),
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            '${day['temp_max']?.round() ?? '--'}°',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              );
                            }).toList(),

                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

// 👇 Advanced Animated Weather Display (Snow Removed)
class AnimatedWeatherDisplay extends StatefulWidget {
  final String? iconCode;
  final Animation<double> animation;

  const AnimatedWeatherDisplay({
    Key? key,
    this.iconCode,
    required this.animation,
  }) : super(key: key);

  @override
  _AnimatedWeatherDisplayState createState() => _AnimatedWeatherDisplayState();
}

class _AnimatedWeatherDisplayState extends State<AnimatedWeatherDisplay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.iconCode == null) {
      return Icon(WeatherIcons.na, size: 80, color: Colors.grey[900]);
    }

    // Determine animation type — SNOW REMOVED
    if (widget.iconCode!.startsWith('09') || widget.iconCode!.startsWith('10')) {
      return _buildRainAnimation();
    } else if (widget.iconCode!.startsWith('11')) {
      return _buildThunderstormAnimation();
    } else if (widget.iconCode!.startsWith('02') || widget.iconCode!.startsWith('03') || widget.iconCode!.startsWith('04')) {
      return _buildCloudAnimation();
    } else if (widget.iconCode!.startsWith('01')) {
      return _buildSunAnimation();
    } else {
      return Icon(_getWeatherIcon(widget.iconCode!), size: 80, color: Colors.grey[900]);
    }
  }

  Widget _buildSunAnimation() {
    return Transform.rotate(
      angle: widget.animation.value * 2 * math.pi,
      child: Icon(WeatherIcons.day_sunny, size: 80, color: Colors.amber[800]),
    );
  }

  Widget _buildCloudAnimation() {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                -20 + 40 * _controller.value, // Float left to right
                0,
              ),
              child: Icon(WeatherIcons.cloud, size: 60, color: Colors.grey[700]),
            );
          },
        ),
        // ✅ FIXED: Added ! to safely access opacity
        Icon(WeatherIcons.cloudy, size: 80, color: Colors.grey[700]!.withOpacity(0.7)),
      ],
    );
  }

  Widget _buildRainAnimation() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          widget.iconCode!.endsWith('d') ? WeatherIcons.day_rain : WeatherIcons.night_alt_rain,
          size: 80,
          color: Colors.blue[600],
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: RainDropPainter(_controller),
          ),
        ),
      ],
    );
  }

  Widget _buildThunderstormAnimation() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(WeatherIcons.thunderstorm, size: 80, color: Colors.grey[800]),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final value = _controller.value;
            final showFlash = (value > 0.8 && value < 0.85) || (value > 0.4 && value < 0.45);
            return AnimatedOpacity(
              opacity: showFlash ? 1.0 : 0.0,
              duration: Duration(milliseconds: 100),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.yellow[100]!.withOpacity(0.9),
                      Colors.transparent,
                    ],
                    center: Alignment.center,
                    radius: 0.8,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  IconData _getWeatherIcon(String iconCode) {
    if (iconCode.startsWith('01')) {
      return iconCode.endsWith('d')
          ? WeatherIcons.day_sunny
          : WeatherIcons.night_clear;
    }
    if (iconCode.startsWith('02')) {
      return iconCode.endsWith('d')
          ? WeatherIcons.day_cloudy
          : WeatherIcons.night_alt_cloudy;
    }
    if (iconCode.startsWith('03')) return WeatherIcons.cloud;
    if (iconCode.startsWith('04')) return WeatherIcons.cloudy;
    if (iconCode.startsWith('09')) return WeatherIcons.showers;
    if (iconCode.startsWith('10')) {
      return iconCode.endsWith('d')
          ? WeatherIcons.day_rain
          : WeatherIcons.night_alt_rain;
    }
    if (iconCode.startsWith('11')) return WeatherIcons.thunderstorm;
    if (iconCode.startsWith('50')) return WeatherIcons.fog;
    return WeatherIcons.na;
  }
}

// 👇 Rain Drop Painter
class RainDropPainter extends CustomPainter {
  final Animation<double> animation;

  RainDropPainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue[400]!
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final random = math.Random(42); // Fixed seed for consistency

    for (int i = 0; i < 15; i++) {
      final x = random.nextDouble() * size.width;
      final startY = -20 - (animation.value * 30) + (i * 10) % 30;
      final endY = startY + 30;

      canvas.drawLine(
        Offset(x, startY),
        Offset(x, endY),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RainDropPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}
